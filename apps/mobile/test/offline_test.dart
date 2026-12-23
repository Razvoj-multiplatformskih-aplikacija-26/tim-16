import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svezko_app/data/local/local_database.dart';
import 'package:svezko_app/data/local_first_sessions.dart';
import 'package:svezko_app/data/local_first_shop.dart';

const kupac1 = User(id: UserId('kupac1'), fullName: 'Ana Kupac', role: UserRole.buyer);
const kupac2 = User(id: UserId('kupac2'), fullName: 'Boris Kupac', role: UserRole.buyer);
const proizvodjac = User(id: UserId('proizvodjac1'), fullName: 'Gazdinstvo Petrović', role: UserRole.producer);

Product honey() => createProduct(
  id: const ProductId('p1'),
  actor: proizvodjac,
  name: 'Bagremov med',
  description: 'Sa Fruške gore',
  category: ProductCategory.honey,
  unit: ProductUnit.jar,
  priceDinars: 900,
  stockUnits: 10,
).valueOrNull!;

Order orderOf(String id, OrderStatus status, {User buyer = kupac1}) => Order(
  id: OrderId(id),
  buyerId: buyer.id,
  producerId: proizvodjac.id,
  lines: [
    OrderLine(
      productId: const ProductId('p1'),
      productName: 'Bagremov med',
      unitPrice: Price.parse(900).valueOrNull!,
      quantity: Quantity.parse(2, available: 10).valueOrNull!,
    ),
  ],
  status: status,
  createdAt: DateTime.utc(2026, 12, 15, 9),
  method: DeliveryMethod.delivery,
  address: DeliveryAddress.parse('Bulevar oslobođenja 1, Novi Sad').valueOrNull,
);

/// Server prodavnice koji se može "isključiti" (avionski režim).
final class FakeShopServer implements ShopRepository,OrderCancellationSender {
  FakeShopServer(this.orders);
  DomainError? rejectCancellation;
  List<Order> orders;
  var reachable = true;

  Future<T> _answer<T>(T value) async {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
    return value;
  }
  /// Ključevi sa kojima je otkazivanje stiglo na server.
  final keys = <String>[];

  @override
  Future<Order> sendCancellation(OrderId orderId, {required String idempotencyKey}) async {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
    if (rejectCancellation case final error?) throw ActionRejected(error);
    keys.add(idempotencyKey);
    final cancelled = orderOf(orderId.value, const Cancelled(CancelReason.byBuyer));
    orders = [for (final order in orders) order.id == orderId ? cancelled : order];
    return cancelled;
  }

  @override
  Future<List<Product>> loadProducts() => _answer([honey()]);

  @override
  Future<List<Order>> loadOrders() => _answer(orders);

  @override
  Future<List<User>> loadProducers() => _answer(const [proizvodjac]);

  @override
  Future<Order> saveOrder(Order order) => _answer(order);
}

final class FakeServerSessions implements SessionRepository {
  User signedIn = kupac1;
  var reachable = true;
  var valid = true;
  final _expirations = StreamController<void>.broadcast();

  void expire() => _expirations.add(null);

  @override
  Future<User?> logIn({required String username, required String password}) async {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
    return signedIn;
  }

  @override
  Future<User?> current() async {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
    return valid ? signedIn : null;
  }

  @override
  Future<void> logOut() async {
    if (!reachable) throw const RepositoryUnavailable('Nema veze sa serverom.');
  }

  @override
  Stream<void> get expirations => _expirations.stream;
}

void main() {
  late LocalDatabase database;
  late FakeShopServer server;
  late FakeServerSessions sessionServer;
  late LocalFirstSessions sessions;
  late LocalFirstShopFeed feed;
  var now = DateTime.utc(2026, 12, 17, 10);

  setUp(() async {
    now = DateTime.utc(2026, 12, 17, 10);
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeShopServer([orderOf('o1', const Pending())]);
    sessionServer = FakeServerSessions();
    sessions = LocalFirstSessions(remote: sessionServer, database: database);
    feed = LocalFirstShopFeed(server: server, sender: server, database: database, clock: () => now);
    await sessions.logIn(username: 'kupac1', password: 'svezko-demo');
  });
  tearDown(() => database.close());

  Future<bool> nothingLeftOnThePhone() async =>
      (await database.select(database.storedProducts).get()).isEmpty &&
      (await database.select(database.storedOrders).get()).isEmpty &&
      (await database.select(database.storedProducers).get()).isEmpty &&
      (await database.select(database.shopRefreshes).get()).isEmpty &&
      (await database.select(database.signedInUsers).get()).isEmpty;

  test('pre prvog osvežavanja baza nema podataka za ekran', () async {
    expect(await feed.watch().first, isNull);
  });

  test('odgovor servera se upisuje u bazu, a ekran ga dobija iz toka nad bazom', () async {
    final seen = <ShopSnapshot?>[];
    final subscription = feed.watch().listen(seen.add);
    await pumpEventQueue();

    await feed.refresh();
    await pumpEventQueue();

    expect(seen.first, isNull);
    final latest = seen.last!;
    expect(latest.orders.single.id, const OrderId('o1'));
    expect(latest.orders.single.address?.value, 'Bulevar oslobođenja 1, Novi Sad');
    expect(latest.products.single.name.value, 'Bagremov med');
    expect(latest.producers.single.fullName, 'Gazdinstvo Petrović');
    expect(latest.refreshedAt, DateTime.utc(2026, 12, 17, 10));
    await subscription.cancel();
  });

  test('ekran koji se zatvori (odjava) prestaje da prati bazu bez čekanja', () async {
    final subscription = feed.watch().listen((_) {});
    await pumpEventQueue();

    await subscription.cancel().timeout(const Duration(seconds: 2));
  });

  test('bez mreže poslednji podaci ostaju u bazi, sa vremenom poslednjeg uspeha', () async {
    await feed.refresh();
    server.reachable = false;
    now = DateTime.utc(2026, 12, 17, 12);

    await expectLater(feed.refresh(), throwsA(isA<RepositoryUnavailable>()));

    final latest = await feed.watch().first;
    expect(latest!.orders.single.id, const OrderId('o1'));
    expect(latest.refreshedAt, DateTime.utc(2026, 12, 17, 10));
  });

  test('porudžbina koju server vrati posle akcije stiže na ekran kroz bazu', () async {
    await feed.refresh();
    final cancelled = feed.watch().firstWhere((s) => s!.orders.single.status is Cancelled);

    await feed.keepOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));

    expect((await cancelled)!.orders.single.status, const Cancelled(CancelReason.byBuyer));
  });

  test('aplikacija pokrenuta bez mreže otvara se sa prijavljenim kupcem i poslednjim podacima', () async {
    await feed.refresh();
    // Gašenje aplikacije: ostaje samo baza na telefonu.
    sessionServer.reachable = false;
    server.reachable = false;
    final restartedSessions = LocalFirstSessions(remote: sessionServer, database: database);
    final restartedFeed = LocalFirstShopFeed(server: server, sender: server, database: database);

    expect(await restartedSessions.current(), kupac1);
    expect((await restartedFeed.watch().first)!.orders.single.id, const OrderId('o1'));
  });

  test('odjava bez mreže ipak briše podatke prijave sa telefona', () async {
    await feed.refresh();
    sessionServer.reachable = false;

    await expectLater(sessions.logOut(), throwsA(isA<RepositoryUnavailable>()));

    expect(await nothingLeftOnThePhone(), isTrue);
    expect(await sessions.current(), isNull);
  });

  test('server kaže da prijava ne važi: podaci prijave se brišu', () async {
    await feed.refresh();
    sessionServer.valid = false;

    expect(await sessions.current(), isNull);
    expect(await nothingLeftOnThePhone(), isTrue);
  });

  test('istekla prijava briše podatke prijave', () async {
    await feed.refresh();
    final cleared = sessions.expirations.first;

    sessionServer.expire();
    await cleared;

    expect(await nothingLeftOnThePhone(), isTrue);
  });

  test('drugi kupac na istom telefonu ne vidi porudžbine prethodnog', () async {
    await feed.refresh();
    await sessions.logOut();

    sessionServer.signedIn = kupac2;
    server.orders = [orderOf('o2', const Pending(), buyer: kupac2)];
    await sessions.logIn(username: 'kupac2', password: 'svezko-demo');
    await feed.refresh();

    final latest = await feed.watch().first;
    expect(latest!.orders.map((o) => o.id), [const OrderId('o2')]);
  });

  test('odgovor koji stigne posle odjave ne ostaje na telefonu', () async {
    await sessions.logOut();

    await feed.refresh();

    expect(await nothingLeftOnThePhone(), isTrue);
  });

  test('otkazivanje bez mreže se upisuje u red i odmah vidi, uz oznaku da čeka slanje', () async {
    await feed.refresh();
    server.reachable = false;

    await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
    await pumpEventQueue();

    final latest = await feed.watch().first;
    expect(latest!.orders.single.status, isA<Cancelled>());
    expect(latest.pending, {const OrderId('o1')});
    expect(await database.select(database.outbox).get(), hasLength(1));
    expect(server.keys, isEmpty);
  });

  test('posle gašenja aplikacije i povratka mreže otkazivanje stiže na server jednom, sa istim ključem', () async {
    await feed.refresh();
    server.reachable = false;
    await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
    await pumpEventQueue();
    final key = (await database.select(database.outbox).getSingle()).idempotencyKey;

    // Gašenje aplikacije, pa povratak mreže: novi izvor nad istom bazom.
    server.reachable = true;
    final restarted = LocalFirstShopFeed(server: server, sender: server, database: database);
    await restarted.refresh();

    expect(server.keys, [key]);
    expect(await database.select(database.outbox).get(), isEmpty);
    final latest = await restarted.watch().first;
    expect(latest!.pending, isEmpty);
    expect(latest.orders.single.status, isA<Cancelled>());
  });
  test('server odbije otkazivanje: izlazi iz reda, ne šalje se ponovo, porudžbina se vraća na stanje sa servera', () async {
    await feed.refresh();
    // Proizvođač je u međuvremenu poslao porudžbinu.
    final shipped = orderOf('o1', Shipped(shippedAt: DateTime.utc(2026, 12, 17, 11)));
    server
      ..orders = [shipped]
      ..rejectCancellation = CancellationNotAllowed(shipped.status);

    await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
    await pumpEventQueue();

    final operation = await database.select(database.outbox).getSingle();
    expect(operation.problem, isNotNull);
    final latest = await feed.watch().first;
    expect(latest!.pending, isEmpty);
    expect(latest.orders.single.status, isA<Shipped>());

    await feed.refresh();
    expect(server.keys, isEmpty, reason: 'odbijena operacija se ne šalje ponovo');
  });

  group('odbijeno otkazivanje', () {
    /// Kupac otkaže bez mreže, a proizvođač u međuvremenu počne pripremu.
    Future<void> cancelWhilePreparing() async {
      await feed.refresh();
      server.reachable = false;
      await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
      await pumpEventQueue();
      server
        ..reachable = true
        ..orders = [orderOf('o1', const Preparing())]
        ..rejectCancellation = const CancellationNotAllowed(Preparing());
      await feed.refresh();
    }

    test('razlog ostaje i posle gašenja aplikacije, dok ga kupac ne pročita', () async {
      await cancelWhilePreparing();
      server.reachable = false;
      final restarted = LocalFirstShopFeed(server: server, sender: server, database: database);

      final latest = (await restarted.watch().first)!;
      final rejection = latest.rejections.single;
      expect(rejection.orderId, const OrderId('o1'));
      expect((rejection.reason! as CancellationNotAllowed).status, const Preparing());
      expect(latest.orders.single.status, const Preparing());
      expect(latest.pending, isEmpty);

      await restarted.acknowledge(rejection.key);

      expect((await restarted.watch().first)!.rejections, isEmpty);
      expect(await database.select(database.outbox).get(), isEmpty);
    });

    test('stanje zbog kog je odbijeno vidi se odmah, bez novog čitanja sa servera', () async {
      await feed.refresh();
      // Lista na serveru je namerno stara: stanje stiže samo uz odbijanje.
      server.rejectCancellation = const CancellationNotAllowed(Preparing());

      await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
      await feed.send();

      expect((await feed.watch().first)!.orders.single.status, const Preparing());
    });

    test('ne vidi ga drugi kupac na istom telefonu, a prvog čeka do sledeće prijave', () async {
      await cancelWhilePreparing();
      await sessions.logOut();

      sessionServer.signedIn = kupac2;
      await sessions.logIn(username: 'kupac2', password: 'svezko-demo');
      await feed.refresh();
      expect((await feed.watch().first)!.rejections, isEmpty);

      await sessions.logOut();
      sessionServer.signedIn = kupac1;
      await sessions.logIn(username: 'kupac1', password: 'svezko-demo');
      await feed.refresh();
      expect((await feed.watch().first)!.rejections, hasLength(1));
    });

    test('otkazivanje koje još čeka slanje ne može da se skloni kao pročitano', () async {
      await feed.refresh();
      server.reachable = false;
      await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
      await pumpEventQueue();
      final waiting = await database.select(database.outbox).getSingle();

      await feed.acknowledge(waiting.idempotencyKey);

      expect(await database.select(database.outbox).get(), hasLength(1));
    });

    test('razlog koji je zapisala starija verzija aplikacije ne obara čitanje', () async {
      await cancelWhilePreparing();
      await database.customUpdate("UPDATE outbox SET problem = 'Porudžbina ne može da se otkaže.'");

      expect((await feed.watch().first)!.rejections.single.reason, isNull);
    });
  });
  test('neposlato otkazivanje preživi odjavu, ne šalje se u ime drugog kupca, a šalje se kada se isti kupac vrati', () async {
    await feed.refresh();
    server.reachable = false;
    await feed.cancelOrder(orderOf('o1', const Cancelled(CancelReason.byBuyer)));
    await pumpEventQueue();

    // Odjava bez mreže.
    sessionServer.reachable = false;
    await expectLater(sessions.logOut(), throwsA(isA<RepositoryUnavailable>()));
    expect(await database.select(database.outbox).get(), hasLength(1), reason: 'ne briše se tiho');

    // Drugi kupac na istom telefonu, uz mrežu.
    server.reachable = true;
    sessionServer
      ..reachable = true
      ..signedIn = kupac2;
    server.orders = [orderOf('o2', const Pending(), buyer: kupac2)];
    await sessions.logIn(username: 'kupac2', password: 'svezko-demo');
    final second = await feed.refresh();
    expect(second.pending, isEmpty, reason: 'drugi kupac ne vidi tuđa otkazivanja');
    expect(server.keys, isEmpty, reason: 'ne šalje se u ime drugog kupca');

    // Prvi kupac se vraća: otkazivanje odlazi na server.
    await sessions.logOut();
    sessionServer.signedIn = kupac1;
    server.orders = [orderOf('o1', const Pending())];
    await sessions.logIn(username: 'kupac1', password: 'svezko-demo');
    await feed.refresh();
    expect(server.keys, hasLength(1));
    expect(await database.select(database.outbox).get(), isEmpty);
  });
}
