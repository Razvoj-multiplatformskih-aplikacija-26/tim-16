import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svezko_app/data/local/local_database.dart';

void main() {
  late LocalDatabase database;

  setUp(() => database = LocalDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('odjava briše podatke prijave, a neposlate operacije ostaju u redu', () async {
    await database.into(database.signedInUsers).insert(
      SignedInUsersCompanion.insert(id: 'kupac1', contract: '{}'),
    );
    await database.into(database.outbox).insert(
      OutboxCompanion.insert(
        idempotencyKey: 'kljuc-1',
        buyerId: 'kupac1',
        orderId: 'o-1001',
        kind: 'cancellation',
        recordedAt: DateTime.utc(2026, 12, 18, 10),
      ),
    );

    await database.clearCache();

    expect(await database.select(database.signedInUsers).get(), isEmpty);
    final queue = await database.select(database.outbox).get();
    expect(queue, hasLength(1));
    expect(queue.single.idempotencyKey, 'kljuc-1');
    expect(queue.single.problem, isNull);
  });

  test('isti ključ ne može dvaput u red', () async {
    OutboxCompanion operation() => OutboxCompanion.insert(
      idempotencyKey: 'isti',
      buyerId: 'kupac1',
      orderId: 'o-1001',
      kind: 'cancellation',
      recordedAt: DateTime.utc(2026, 12, 18, 10),
    );
    await database.into(database.outbox).insert(operation());

    expect(() => database.into(database.outbox).insert(operation()), throwsA(isA<SqliteException>()));
  });
}