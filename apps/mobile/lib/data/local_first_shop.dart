import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:mapping/mapping.dart';

import 'local/local_database.dart';

/// Ekrani kupca čitaju samo iz lokalne baze.
///
/// [refresh] pita server i upisuje odgovor u bazu; ekran promenu dobija kroz
/// [watch], tok nad tabelama. Kada server nije dostupan, u bazi ostaju podaci
/// sa poslednjeg uspešnog osvežavanja, pa i posle gašenja aplikacije.
///
/// Otkazivanje ide kroz trajni red (tabela `Outbox`): upisuje se odmah, a na
/// server stiže kada ima veze, sa ključem koji je dobilo pri upisu u red.
/// Pravila ponavljanja: docs/sinhronizacija.md.
final class LocalFirstShopFeed implements ShopFeed {
  LocalFirstShopFeed({
    required this.server,
    required this.sender,
    required this.database,
    this._clock = DateTime.now,
  });

  final ShopRepository server;
  final OrderCancellationSender sender;
  final LocalDatabase database;
  final DateTime Function() _clock;

  static const _refreshRow = 1;
  static final _random = Random.secure();

  /// Slanje koje je u toku; drugo ne počinje dok se ono ne završi.
  Future<void>? _sending;

  /// Upit nad svim tabelama ekrana: drift ga ponovo izvrši posle svake
  /// izmene bilo koje od njih (jednom po transakciji).
  @override
  Stream<ShopSnapshot?> watch() => database
      .customSelect(
    'SELECT 1',
    readsFrom: {
      database.storedProducts,
      database.storedOrders,
      database.storedProducers,
      database.shopRefreshes,
      database.outbox,
    },
  )
      .watch()
      .asyncMap((_) => _read());

  @override
  Future<ShopSnapshot> refresh() async {
    // Prvo red: ono što je kupac uradio bez mreže stiže na server pre nego
    // što ga pitamo za novo stanje.
    await send();
    final products = await server.loadProducts();
    final orders = await server.loadOrders();
    final producers = await server.loadProducers();
    final refreshedAt = _clock();
    await database.transaction(() async {
      // Odgovor koji stigne posle odjave ne sme da ostane na uređaju.
      if (!await _signedIn()) return;
      // Porudžbina čije otkazivanje još čeka slanje zadržava lokalno stanje,
      // inače bi kupac video kako se otkazivanje "vratilo".
      final waiting = await _waitingOrderIds();
      await database.delete(database.storedProducts).go();
      await (database.delete(database.storedOrders)..where((row) => row.id.isNotIn(waiting))).go();
      await database.delete(database.storedProducers).go();
      await database.batch((batch) {
        batch
          ..insertAll(database.storedProducts, [
            for (final product in products)
              StoredProductsCompanion.insert(
                id: product.id.value,
                contract: jsonEncode(productToDto(product, ownerView: true).toJson()),
              ),
          ])
          ..insertAll(database.storedOrders, [
            for (final order in orders)
              if (!waiting.contains(order.id.value)) _orderRow(order),
          ])
          ..insertAll(database.storedProducers, [
            for (final producer in producers)
              StoredProducersCompanion.insert(
                id: producer.id.value,
                contract: jsonEncode(producerToDto(producer).toJson()),
              ),
          ]);
      });
      await database
          .into(database.shopRefreshes)
          .insertOnConflictUpdate(ShopRefreshesCompanion.insert(id: Value(_refreshRow), refreshedAt: refreshedAt));
    });
    return await _read() ??
        ShopSnapshot(products: products, orders: orders, producers: producers, refreshedAt: refreshedAt);
  }

  @override
  Future<void> keepOrder(Order order) => database.transaction(() async {
    if (!await _signedIn()) return;
    await database.into(database.storedOrders).insertOnConflictUpdate(_orderRow(order));
  });

  /// Otkazivanje se upisuje u lokalnu porudžbinu i u red u istoj transakciji:
  /// ili se desi oboje, ili ništa. Ključ nastaje ovde, pri upisu u red.
  @override
  Future<void> cancelOrder(Order cancelled) async {
    await database.transaction(() async {
      final buyer = await _signedInId();
      if (buyer == null) return;
      await database.into(database.storedOrders).insertOnConflictUpdate(_orderRow(cancelled));
      await database.into(database.outbox).insert(
        OutboxCompanion.insert(
          idempotencyKey: _newKey(),
          buyerId: buyer,
          orderId: cancelled.id.value,
          kind: 'cancellation',
          recordedAt: _clock().toUtc(),
        ),
      );
    });
    // Slanje počinje bez akcije korisnika; ekran ne čeka na njega.
    unawaited(send());
  }

  /// Šalje operacije prijavljenog kupca, redom kojim su napravljene.
  /// Istovremeno radi samo jedno slanje, da isti ključ ne ode dvaput odjednom.
  Future<void> send() => _sending ??= _sendAll().whenComplete(() => _sending = null);

  Future<void> _sendAll() async {
    final buyer = await _signedInId();
    if (buyer == null) return;
    final queue = await (database.select(database.outbox)
      ..where((row) => row.buyerId.equals(buyer) & row.problem.isNull())
      ..orderBy([(row) => OrderingTerm.asc(row.id)]))
        .get();
    for (final operation in queue) {
      final Order saved;
      try {
        saved = await sender.sendCancellation(
          OrderId(operation.orderId),
          idempotencyKey: operation.idempotencyKey,
        );
      } on RepositoryUnavailable {
        // Nema veze, istek vremena ili greška servera (5xx): operacija ostaje
        // u redu i šalje se pri sledećem osvežavanju.
        return;
      } on SessionEnded {
        // Prijava je istekla: operacija čeka da se isti kupac ponovo prijavi.
        return;
      } on ActionRejected catch (rejection) {
        // Server je odbio pravilom (npr. porudžbina je u međuvremenu poslata).
        await _reject(operation, problemOf(rejection.error));
        continue;
      } on ActionRefused catch (refusal) {
        // Prethodni pokušaj sa istim ključem server još obrađuje: probaj kasnije.
        if (refusal.code == ErrorCodes.idempotencyKeyInUse) return;
        // Server je odbio iz drugog razloga (403, 404...): ni ponovo neće uspeti.
        await _reject(operation, ProblemDto(status: 400, code: refusal.code, params: refusal.params));
        continue;
      }
      // Server je prihvatio: operacija izlazi iz reda, a porudžbina dobija
      // stanje kakvo je server vratio.
      await database.transaction(() async {
        await (database.delete(database.outbox)..where((row) => row.id.equals(operation.id))).go();
        if (await _signedIn()) {
          await database.into(database.storedOrders).insertOnConflictUpdate(_orderRow(saved));
        }
      });
    }
  }

  /// Server je odbio operaciju: ona izlazi iz reda i ne šalje se ponovo,
  /// razlog ostaje zapisan za kupca, a porudžbina se vraća na stanje sa servera.
  ///
  /// Razlog se čuva u obliku ugovora, a ne kao gotova poruka: aplikacija od
  /// njega pravi poruku tek kada je prikazuje.
  Future<void> _reject(OutboxData operation, ProblemDto problem) async {
    final restored = await database.transaction(() async {
      await (database.update(database.outbox)..where((row) => row.id.equals(operation.id)))
          .write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
      // Uz odbijeno otkazivanje server šalje stanje zbog kog je odbio, pa se
      // ono upisuje zajedno sa razlogom, i ako veza odmah zatim pukne.
      if (domainErrorOf(problem) case CancellationNotAllowed(:final status)) {
        final stored = await (database.select(database.storedOrders)
          ..where((row) => row.id.equals(operation.orderId)))
            .getSingleOrNull();
        if (stored != null) await keepOrder(_orderFrom(stored).withStatus(status));
        return true;
      }
      return false;
    });
    if (restored) return;
    try {
      final current = (await server.loadOrders())
          .where((order) => order.id.value == operation.orderId)
          .firstOrNull;
      if (current != null) await keepOrder(current);
    } catch (_) {
      // Bez veze: stanje sa servera stiže pri sledećem osvežavanju.
    }
  }

  /// Kupac je pročitao razlog. Operacija koja još čeka slanje se ne dira.
  @override
  Future<void> acknowledge(String key) async {
    await (database.delete(database.outbox)..where((row) => row.idempotencyKey.equals(key) & row.problem.isNotNull()))
        .go();
  }

  Future<ShopSnapshot?> _read() async {
    final refresh = await database.select(database.shopRefreshes).getSingleOrNull();
    if (refresh == null) return null;
    final products = await database.select(database.storedProducts).get();
    final orders = await database.select(database.storedOrders).get();
    final producers = await database.select(database.storedProducers).get();
    final waiting = await _waitingOrderIds();
    final readOrders = [for (final row in orders) _orderFrom(row)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ShopSnapshot(
      products: [for (final row in products) productFromDto(ProductDto.fromJson(_object(row.contract)))],
      orders: readOrders,
      producers: [for (final row in producers) producerFromDto(ProducerDto.fromJson(_object(row.contract)))],
      refreshedAt: refresh.refreshedAt,
      pending: {for (final id in waiting) OrderId(id)},
      rejections: await _rejections(),
    );
  }

  /// Porudžbine prijavljenog kupca čije otkazivanje čeka slanje.
  /// Tuđe operacije (drugog kupca na istom telefonu) se ne vide.
  Future<Set<String>> _waitingOrderIds() async {
    final buyer = await _signedInId();
    if (buyer == null) return const {};
    final rows = await (database.select(database.outbox)
      ..where((row) => row.buyerId.equals(buyer) & row.problem.isNull()))
        .get();
    return {for (final row in rows) row.orderId};
  }

  /// Odbijena otkazivanja prijavljenog kupca, redom kojim su napravljena.
  Future<List<RejectedCancellation>> _rejections() async {
    final buyer = await _signedInId();
    if (buyer == null) return const [];
    final rows = await (database.select(database.outbox)
      ..where((row) => row.buyerId.equals(buyer) & row.problem.isNotNull())
      ..orderBy([(row) => OrderingTerm.asc(row.id)]))
        .get();
    return [
      for (final row in rows)
        RejectedCancellation(
          key: row.idempotencyKey,
          orderId: OrderId(row.orderId),
          reason: _reasonOf(row.problem!),
        ),
    ];
  }

  static DomainError? _reasonOf(String problem) {
    try {
      return domainErrorOf(ProblemDto.fromJson(_object(problem)));
    } on FormatException {
      // Prethodna verzija aplikacije je ovde čuvala gotovu poruku.
      return null;
    }
  }

  static Order _orderFrom(StoredOrder row) => orderFromDto(OrderDto.fromJson(_object(row.contract)));

  StoredOrdersCompanion _orderRow(Order order) =>
      StoredOrdersCompanion.insert(id: order.id.value, contract: jsonEncode(orderToDto(order).toJson()));

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  Future<bool> _signedIn() async => await _signedInId() != null;

  /// 128 nasumičnih bitova kao heks tekst; ponavljanje je praktično nemoguće.
  static String _newKey() =>
      [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();

  static JsonMap _object(String json) => jsonDecode(json) as JsonMap;
}