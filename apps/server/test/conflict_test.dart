@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:contract/contract.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:test/test.dart';

import 'support.dart';

// Pravilo sukoba iz docs/sinhronizacija.md: važi izmena koja je prva stigla na
// server, a ista namera nije sukob.

late Pool<void> database;
late RelicServer server;
late Uri base;

/// Proizvod p7 pripada proizvođaču pr-7.
const product = 'p7';
const producer = 'pr-7';

Future<http.Response> post(String path, String user, JsonMap body, {String? key}) => http.post(
  base.replace(path: path),
  headers: {'Content-Type': 'application/json', ...authAs(user), ApiHeaders.idempotencyKey: ?key},
  body: jsonEncode(body),
);

/// Otkazivanje iz reda na telefonu; svaki telefon ima svoj ključ.
Future<http.Response> cancel(String orderId, {required String by, String? key}) =>
    post(ApiPaths.orderCancellation(orderId), by, const {}, key: key);

Future<http.Response> change(String orderId, String status, {String by = producer}) =>
    post(ApiPaths.orderStatus(orderId), by, {'status': status});

Future<String> placedBy(String buyer, {int quantity = 1}) async {
  final placed = await post(ApiPaths.orders, buyer, {
    'lines': [
      {'productId': product, 'quantity': quantity},
    ],
    'method': 'pickup',
  });
  expect(placed.statusCode, 201, reason: placed.body);
  return orderOf(placed).id;
}

OrderDto orderOf(http.Response response) => OrderDto.fromJson(asObject(jsonDecode(response.body)));

ProblemDto problemIn(http.Response response) => ProblemDto.fromJson(asObject(jsonDecode(response.body)));

/// Stanje porudžbine kakvo [user] dobija pri sledećem osvežavanju.
Future<JsonMap> seenBy(String user, String orderId) async {
  final answer = await http.get(base.replace(path: ApiPaths.orders), headers: authAs(user));
  final page = PageDto.fromJson(asObject(jsonDecode(answer.body)), OrderDto.fromJson);
  return page.items.singleWhere((order) => order.id == orderId).status.toJson();
}

Future<int> stock() async {
  final rows = await database.execute(
    Sql.named('SELECT stock_units FROM products WHERE id = @id'),
    parameters: {'id': product},
  );
  return rows.single.single! as int;
}

void main() {
  setUpAll(() async {
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS svezko_test_conflict WITH (FORCE)');
    await admin.execute('CREATE DATABASE svezko_test_conflict');
    await admin.close();

    final url = Uri.parse(config.databaseUrl);
    database = Pool<void>.withUrl(url.replace(path: '/svezko_test_conflict').toString());
    await applyMigrations(database);
    for (var n = 1; n <= 7; n++) {
      await database.execute(
        Sql.named("INSERT INTO users (id, full_name, role) VALUES (@id, @name, 'buyer')"),
        parameters: {'id': 'u-test-$n', 'name': 'Test kupac $n'},
      );
    }

    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        ShopHandlers(store: ShopStore(database)),
        testSessions(database),
        idempotency: IdempotencyKeys(database),
        corsOrigins: const [testOrigin],
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  group('sukob', () {
    test('priprema je počela pre nego što je otkazivanje stiglo: odbija se, uz stanje zbog kog je odbijeno', () async {
      final id = await placedBy('u-test-1');
      await change(id, 'accepted');
      await change(id, 'preparing');
      final reserved = await stock();

      final late = await cancel(id, by: 'u-test-1', key: 'telefon-$id');

      expect(late.statusCode, 409);
      expect(problemIn(late).code, ErrorCodes.cancellationNotAllowed);
      expect(problemIn(late).params['status'], {'code': 'preparing'});
      expect(await stock(), reserved, reason: 'odbijeno otkazivanje ne vraća zalihu');
      expect(await seenBy('u-test-1', id), {'code': 'preparing'});
      expect(await seenBy(producer, id), await seenBy('u-test-1', id));
    });

    test('otkazivanje je stiglo pre prihvatanja: izmena proizvođača se odbija, oba vide otkazanu', () async {
      final id = await placedBy('u-test-2');
      await cancel(id, by: 'u-test-2', key: 'telefon-$id');

      final late = await change(id, 'accepted');

      expect(late.statusCode, 409);
      expect(problemIn(late).code, ErrorCodes.transitionNotAllowed);
      expect(problemIn(late).params['from'], {'code': 'cancelled', 'cancelledBy': 'buyer'});
      expect(await seenBy('u-test-2', id), {'code': 'cancelled', 'cancelledBy': 'buyer'});
      expect(await seenBy(producer, id), await seenBy('u-test-2', id));
    });

    test('otkazivanje i početak pripreme u istom trenutku: prolazi tačno jedno, a oba vide isto', () async {
      final id = await placedBy('u-test-3');
      await change(id, 'accepted');

      final answers = await Future.wait([cancel(id, by: 'u-test-3', key: 'telefon-$id'), change(id, 'preparing')]);

      expect(answers.map((answer) => answer.statusCode), unorderedEquals([200, 409]));
      final accepted = answers.firstWhere((answer) => answer.statusCode == 200);
      expect(await seenBy('u-test-3', id), orderOf(accepted).status.toJson());
      expect(await seenBy(producer, id), orderOf(accepted).status.toJson());
    });

    test('prihvaćena porudžbina sme da se otkaže, pa to nije sukob', () async {
      final id = await placedBy('u-test-4');
      await change(id, 'accepted');

      expect((await cancel(id, by: 'u-test-4', key: 'telefon-$id')).statusCode, 200);
    });
  });

  group('ista namera', () {
    test('kupac otkaže sa dva telefona: oba uspevaju, a zaliha se vraća jednom', () async {
      final before = await stock();
      final id = await placedBy('u-test-5', quantity: 2);
      expect(await stock(), before - 2);

      final answers = await Future.wait([
        cancel(id, by: 'u-test-5', key: 'prvi-telefon-$id'),
        cancel(id, by: 'u-test-5', key: 'drugi-telefon-$id'),
      ]);

      expect(answers.map((answer) => answer.statusCode), [200, 200]);
      expect(answers.last.body, answers.first.body);
      expect(await stock(), before);
    });

    test('proizvođač je već otkazao: kupac dobija uspeh, a ostaje zabeleženo ko je otkazao prvi', () async {
      final before = await stock();
      final id = await placedBy('u-test-6');
      await cancel(id, by: producer);

      final second = await cancel(id, by: 'u-test-6', key: 'telefon-$id');

      expect(second.statusCode, 200);
      expect(orderOf(second).status.toJson(), {'code': 'cancelled', 'cancelledBy': 'producer'});
      expect(await stock(), before);
    });

    test('ko nema pravo na izmenu dobija grešku i kada je porudžbina već u tom stanju', () async {
      final id = await placedBy('u-test-7');
      await change(id, 'accepted');

      final answer = await change(id, 'accepted', by: 'u-test-7');

      expect(answer.statusCode, 403);
      expect(problemIn(answer).code, ErrorCodes.notAuthorized);
    });
  });
}
