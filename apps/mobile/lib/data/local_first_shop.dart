import 'dart:convert';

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
final class LocalFirstShopFeed implements ShopFeed {
  LocalFirstShopFeed({required this.server, required this.database, this._clock = DateTime.now});

  final ShopRepository server;
  final LocalDatabase database;
  final DateTime Function() _clock;

  static const _refreshRow = 1;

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
        },
      )
      .watch()
      .asyncMap((_) => _read());

  @override
  Future<ShopSnapshot> refresh() async {
    final products = await server.loadProducts();
    final orders = await server.loadOrders();
    final producers = await server.loadProducers();
    final refreshedAt = _clock();
    await database.transaction(() async {
      // Odgovor koji stigne posle odjave ne sme da ostane na uređaju.
      if (!await _signedIn()) return;
      await database.delete(database.storedProducts).go();
      await database.delete(database.storedOrders).go();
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
          ..insertAll(database.storedOrders, [for (final order in orders) _orderRow(order)])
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
    return ShopSnapshot(products: products, orders: orders, producers: producers, refreshedAt: refreshedAt);
  }

  @override
  Future<void> keepOrder(Order order) => database.transaction(() async {
    if (!await _signedIn()) return;
    await database.into(database.storedOrders).insertOnConflictUpdate(_orderRow(order));
  });

  Future<ShopSnapshot?> _read() async {
    final refresh = await database.select(database.shopRefreshes).getSingleOrNull();
    if (refresh == null) return null;
    final products = await database.select(database.storedProducts).get();
    final orders = await database.select(database.storedOrders).get();
    final producers = await database.select(database.storedProducers).get();
    final readOrders = [for (final row in orders) orderFromDto(OrderDto.fromJson(_object(row.contract)))]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ShopSnapshot(
      products: [for (final row in products) productFromDto(ProductDto.fromJson(_object(row.contract)))],
      orders: readOrders,
      producers: [for (final row in producers) producerFromDto(ProducerDto.fromJson(_object(row.contract)))],
      refreshedAt: refresh.refreshedAt,
    );
  }

  StoredOrdersCompanion _orderRow(Order order) =>
      StoredOrdersCompanion.insert(id: order.id.value, contract: jsonEncode(orderToDto(order).toJson()));

  Future<bool> _signedIn() async => await database.select(database.signedInUsers).getSingleOrNull() != null;

  static JsonMap _object(String json) => jsonDecode(json) as JsonMap;
}
