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

late Pool<void> database;
late RelicServer server;
late Uri base;

/// Otkazivanje kako ga šalje red na telefonu: sa ključem.
Future<http.Response> cancel(String orderId, {required String user, String? key}) => http.post(
  base.replace(path: ApiPaths.orderCancellation(orderId)),
  headers: {'Content-Type': 'application/json', ...authAs(user), ApiHeaders.idempotencyKey: ?key},
  body: jsonEncode(const <String, Object?>{}),
);

String codeOf(http.Response response) => asObject(jsonDecode(response.body))['code']! as String;

Future<String> statusOf(String orderId) async {
  final rows = await database.execute(Sql.named('SELECT status FROM orders WHERE id = @id'), parameters: {'id': orderId});
  return rows.single.single! as String;
}

Future<int> keysSaved(String key) async {
  final rows = await database.execute(
    Sql.named('SELECT count(*) FROM idempotency_keys WHERE key = @key'),
    parameters: {'key': key},
  );
  return rows.single.single! as int;
}

void main() {
  setUpAll(() async {
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS svezko_test_idempotency WITH (FORCE)');
    await admin.execute('CREATE DATABASE svezko_test_idempotency');
    await admin.close();

    final url = Uri.parse(config.databaseUrl);
    database = Pool<void>.withUrl(url.replace(path: '/svezko_test_idempotency').toString());
    await applyMigrations(database);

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

  test('isti zahtev dvaput sa istim ključem: isti odgovor i jedan efekat', () async {
    // o-1001 je porudžbina kupca u-buyer-1 na čekanju.
    final first = await cancel('o-1001', user: 'u-buyer-1', key: 'otkazi-o-1001');
    final repeated = await cancel('o-1001', user: 'u-buyer-1', key: 'otkazi-o-1001');

    expect([first.statusCode, repeated.statusCode], [200, 200]);
    expect(repeated.body, first.body);
    expect(first.headers['idempotent-replayed'], isNull);
    expect(repeated.headers['idempotent-replayed'], 'true');
    expect(await statusOf('o-1001'), 'cancelled');
    expect(await keysSaved('otkazi-o-1001'), 1);
  });

  test('isti ključ za drugi zahtev se odbija i ne menja ništa', () async {
    await cancel('o-1004', user: 'u-buyer-1', key: 'jedan-kljuc');
    final other = await cancel('o-1002', user: 'u-buyer-1', key: 'jedan-kljuc');

    expect(other.statusCode, 422);
    expect(codeOf(other), ErrorCodes.idempotencyKeyReused);
    expect(await statusOf('o-1002'), 'accepted');
  });

  test('dok prvi zahtev sa ključem još radi, drugi dobija 409', () async {
    await cancel('o-1003', user: 'u-buyer-1', key: 'u-toku');
    // Kao da server još obrađuje prvi zahtev: odgovor još nije zapamćen.
    await database.execute("UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = 'u-toku'");

    final running = await cancel('o-1003', user: 'u-buyer-1', key: 'u-toku');

    expect(running.statusCode, 409);
    expect(codeOf(running), ErrorCodes.idempotencyKeyInUse);
  });

  test('ključ važi po korisniku: isti ključ drugog kupca je nov zahtev', () async {
    final mine = await cancel('o-1007', user: 'u-buyer-2', key: 'otkazi-o-1001');

    expect(mine.headers['idempotent-replayed'], isNull);
    expect(await keysSaved('otkazi-o-1001'), 2);
  });
}