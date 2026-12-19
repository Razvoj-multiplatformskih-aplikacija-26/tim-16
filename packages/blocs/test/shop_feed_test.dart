import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

const buyer = User(id: UserId('buyer-1'), fullName: 'Marko Kupac', role: UserRole.buyer);
const producer = User(id: UserId('prod-1'), fullName: 'Jelena Proizvođač', role: UserRole.producer);

Product honey() => createProduct(
  id: const ProductId('p1'),
  actor: producer,
  name: 'Bagremov med',
  description: 'Sa Fruške gore',
  category: ProductCategory.honey,
  unit: ProductUnit.jar,
  priceDinars: 900,
  stockUnits: 10,
).valueOrNull!;

Order orderOf(String id, OrderStatus status) => Order(
  id: OrderId(id),
  buyerId: buyer.id,
  producerId: producer.id,
  lines: [
    OrderLine(
      productId: const ProductId('p1'),
      productName: 'Bagremov med',
      unitPrice: Price.parse(900).valueOrNull!,
      quantity: Quantity.parse(1, available: 10).valueOrNull!,
    ),
  ],
  status: status,
  createdAt: DateTime.utc(2026, 12, 1),
  method: DeliveryMethod.pickup,
);

/// Server koji se može "isključiti".
final class SwitchableServer implements ShopRepository {
  SwitchableServer({required this.orders});

  List<Order> orders;
  var reachable = true;

  void _check() {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
  }

  @override
  Future<List<User>> loadProducers() async {
    _check();
    return [producer];
  }

  @override
  Future<List<Product>> loadProducts() async {
    _check();
    return [honey()];
  }

  @override
  Future<List<Order>> loadOrders() async {
    _check();
    return orders;
  }

  @override
  Future<Order> saveOrder(Order order) async {
    _check();
    return order;
  }
}

final class EmptyServer extends SwitchableServer {
  EmptyServer() : super(orders: const []);

  @override
  Future<List<Product>> loadProducts() async {
    await super.loadProducts();
    return const [];
  }
}

/// Izvor koji već ima podatke sa prethodnog pokretanja, a server ne odgovara:
/// tako se ponaša lokalna baza bez mreže.
final class StoredFeed implements ShopFeed {
  StoredFeed(this.stored);

  final ShopSnapshot stored;

  @override
  Future<void> cancelOrder(Order cancelled) async {}

  final acknowledged = <String>[];

  @override
  Future<void> acknowledge(String key) async => acknowledged.add(key);

  @override
  Stream<ShopSnapshot?> watch() => Stream.value(stored);

  @override
  Future<ShopSnapshot> refresh() async => throw const RepositoryUnavailable('Nema veze sa serverom.');

  @override
  Future<void> keepOrder(Order order) async {}
}

Future<ShopLoaded> loadedWhere(ShopBloc bloc, bool Function(ShopLoaded) test) async =>
    await bloc.stream.firstWhere((s) => s is ShopLoaded && test(s)) as ShopLoaded;

void main() {
  group('razlog neuspeha za korisnika', () {
    test('„nema veze“ i „server ne radi“ su različite poruke, bez tehničkog teksta', () {
      final noNetwork = refreshFailureMessage(const RepositoryUnavailable('Mreža: Connection refused'));
      final serverDown = refreshFailureMessage(const RepositoryUnavailable('500 server_error', serverFault: true));

      expect(noNetwork, 'Nema veze sa serverom. Proverite internet.');
      expect(serverDown, 'Server trenutno ne radi. Pokušajte malo kasnije.');
      expect('$noNetwork $serverDown', isNot(contains('500')));
      expect('$noNetwork $serverDown', isNot(contains('Connection')));
    });

    test('proizvođač čija izmena nije prošla saznaje da je kupac otkazao', () {
      final error = TransitionNotAllowed(
        from: const Cancelled(CancelReason.byBuyer),
        to: Accepted(acceptedAt: DateTime.utc(2026, 12, 20)),
      );

      expect(error.message, 'Kupac je otkazao ovu porudžbinu, pa njen status više ne može da se menja.');
    });

    test('porudžbina bez mreže ne prolazi, a kupac saznaje da je potrebna veza', () async {
      final server = SwitchableServer(orders: const []);
      final bloc = ShopBloc(repository: server, currentUser: buyer)..add(const LoadShopDataEvent());
      await loadedWhere(bloc, (s) => s.products.isNotEmpty);

      server.reachable = false;
      bloc.add(const CreateOrderEvent(productId: ProductId('p1'), quantity: 1));
      final state = await loadedWhere(bloc, (s) => s.feedback != null);

      expect(errorMessageOf(state.feedback!), startsWith('Za ovu radnju je potrebna veza sa serverom.'));
      expect(state.orders, isEmpty);
      await bloc.close();
    });
  });

  group('OnlineShopFeed', () {
    test('pre prvog osvežavanja nema podataka, posle ima i zna kada su stigli', () async {
      final feed = OnlineShopFeed(
        repository: SwitchableServer(orders: [orderOf('o1', const Pending())]),
        clock: () => DateTime.utc(2026, 12, 17, 10),
      );
      final seen = <ShopSnapshot?>[];
      final subscription = feed.watch().listen(seen.add);

      await feed.refresh();
      await pumpEventQueue();

      expect(seen.first, isNull);
      expect(seen.last!.orders.single.id, const OrderId('o1'));
      expect(seen.last!.refreshedAt, DateTime.utc(2026, 12, 17, 10));
      await subscription.cancel();
    });

    test('porudžbina koju je server vratio zamenjuje staru u izvoru', () async {
      final feed = OnlineShopFeed(repository: SwitchableServer(orders: [orderOf('o1', const Pending())]));
      await feed.refresh();

      await feed.keepOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));

      final latest = await feed.watch().first;
      expect(latest!.orders.single.status, isA<Cancelled>());
    });
  });

  group('ShopBloc prati izvor', () {
    test('ekran dobija promenu iz izvora, ne iz odgovora na svoj zahtev', () async {
      final feed = OnlineShopFeed(repository: SwitchableServer(orders: [orderOf('o1', const Pending())]));
      final bloc = ShopBloc(repository: SwitchableServer(orders: const []), feed: feed, currentUser: buyer)
        ..add(const LoadShopDataEvent());
      await loadedWhere(bloc, (s) => s.orders.isNotEmpty);

      unawaited(feed.keepOrder(orderOf('o1', const Preparing())));

      final state = await loadedWhere(bloc, (s) => s.orders.single.status is Preparing);
      expect(state.orders.single.status, const Preparing());
      await bloc.close();
    });

    test('osvežavanje ne uspe: podaci ostaju uz razlog, a sledeći uspeh ga briše', () async {
      var now = DateTime.utc(2026, 12, 17, 10);
      final server = SwitchableServer(orders: [orderOf('o1', const Pending())]);
      final bloc = ShopBloc(repository: server, currentUser: buyer, clock: () => now)..add(const LoadShopDataEvent());
      final first = await loadedWhere(bloc, (s) => s.refreshedAt != null);
      expect(first.refreshedAt, DateTime.utc(2026, 12, 17, 10));

      server.reachable = false;
      bloc.add(const LoadShopDataEvent());
      final offline = await loadedWhere(bloc, (s) => s.refreshFailure != null);
      expect(offline.refreshFailure, isA<RepositoryUnavailable>());
      expect(offline.orders.single.id, const OrderId('o1'));
      expect(offline.refreshedAt, DateTime.utc(2026, 12, 17, 10));

      server.reachable = true;
      now = DateTime.utc(2026, 12, 17, 11);
      bloc.add(const LoadShopDataEvent());
      final back = await loadedWhere(bloc, (s) => s.refreshFailure == null && s.refreshedAt!.hour == 11);
      expect(back.orders.single.id, const OrderId('o1'));
      await bloc.close();
    });

    test('osvežavanje po tajmeru primeti prekid veze bez akcije korisnika', () async {
      final server = SwitchableServer(orders: [orderOf('o1', const Pending())]);
      final bloc = ShopBloc(
        repository: server,
        currentUser: buyer,
        refreshEvery: const Duration(milliseconds: 20),
      )..add(const LoadShopDataEvent());
      await loadedWhere(bloc, (s) => s.refreshedAt != null);

      server.reachable = false;

      final offline = await loadedWhere(bloc, (s) => s.refreshFailure != null);
      expect(offline.orders.single.id, const OrderId('o1'));
      await bloc.close();
    });

    test('kupac bez porudžbina i ponude i dalje zna vreme osvežavanja i razlog neuspeha', () async {
      final server = EmptyServer();
      final bloc = ShopBloc(repository: server, currentUser: buyer, clock: () => DateTime.utc(2026, 12, 17, 10))
        ..add(const LoadShopDataEvent());
      final empty = await bloc.stream.firstWhere((s) => s is ShopEmpty) as ShopEmpty;
      expect(empty.refreshedAt, DateTime.utc(2026, 12, 17, 10));

      server.reachable = false;
      bloc.add(const LoadShopDataEvent());
      final offline = await bloc.stream.firstWhere((s) => s.refreshFailure != null);
      expect(offline, isA<ShopEmpty>());
      expect(offline.refreshedAt, DateTime.utc(2026, 12, 17, 10));
      await bloc.close();
    });

    test('odbijeno otkazivanje stiže do ekrana iz izvora, a pročitano se javlja izvoru', () async {
      const rejection = RejectedCancellation(
        key: 'k-1',
        orderId: OrderId('o1'),
        reason: CancellationNotAllowed(Preparing()),
      );
      final feed = StoredFeed(
        ShopSnapshot(
          products: [honey()],
          orders: [orderOf('o1', const Preparing())],
          producers: const [producer],
          refreshedAt: DateTime.utc(2026, 12, 16, 20),
          rejections: const [rejection],
        ),
      );
      final bloc = ShopBloc(repository: SwitchableServer(orders: const []), feed: feed, currentUser: buyer)
        ..add(const LoadShopDataEvent());

      // Ostaje i kada osvežavanje ne uspe.
      final state = await loadedWhere(bloc, (s) => s.refreshFailure != null);
      expect(state.rejections, const [rejection]);

      bloc.add(const AcknowledgeRejectionEvent('k-1'));
      await pumpEventQueue();
      expect(feed.acknowledged, ['k-1']);
      await bloc.close();
    });

    test('server ne odgovara, a izvor ima podatke: ekran ih prikazuje uz razlog', () async {
      final stored = ShopSnapshot(
        products: [honey()],
        orders: [orderOf('o1', const Pending())],
        producers: const [producer],
        refreshedAt: DateTime.utc(2026, 12, 16, 20),
      );
      final bloc = ShopBloc(
        repository: SwitchableServer(orders: const [])..reachable = false,
        feed: StoredFeed(stored),
        currentUser: buyer,
      )..add(const LoadShopDataEvent());

      final state = await loadedWhere(bloc, (s) => s.refreshFailure != null);

      expect(state.orders.single.id, const OrderId('o1'));
      expect(state.producerName(producer.id), 'Jelena Proizvođač');
      expect(state.refreshedAt, DateTime.utc(2026, 12, 16, 20));
      expect(state.refreshFailure, isA<RepositoryUnavailable>());
      await bloc.close();
    });
  });
}
