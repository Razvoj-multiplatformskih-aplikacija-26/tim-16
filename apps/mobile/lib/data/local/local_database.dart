import 'package:drift/drift.dart';

part 'local_database.g.dart';

// Na telefonu se čuva tačno ono što je server poslednji put poslao, u obliku
// ugovora (JSON iz packages/contract): kada se domen promeni, stari zapisi se
// čitaju istim mapiranjem kao odgovor servera.

/// Ponuda (proizvodi) u trenutku poslednjeg osvežavanja.
class StoredProducts extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Porudžbine prijavljenog kupca; server šalje samo njegove.
class StoredOrders extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredProducers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Jedan red: kada je server poslednji put uspešno odgovorio.
class ShopRefreshes extends Table {
  IntColumn get id => integer()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Ko je prijavljen, da bi se aplikacija bez mreže otvorila sa njim.
/// Lozinka se ne čuva; token je u bezbednom skladištu platforme.
class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Outbox extends Table{
  IntColumn get id=>integer().autoIncrement()();

  TextColumn get idempotencyKey => text().unique()();

  TextColumn get buyerId => text()();

  TextColumn get orderId => text()();

  TextColumn get kind => text()();

  DateTimeColumn get recordedAt => dateTime()();

  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredProducts, StoredOrders, StoredProducers, ShopRefreshes, SignedInUsers,Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  /// Telefon koji već ima bazu verzije 1 dobija samo novu tabelu;
  /// postojeći podaci ostaju.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(outbox);
    },
  );

  /// Briše podatke prijave sa uređaja (ponudu, porudžbine, ko je prijavljen),
  /// ali ne i red operacija: neposlate operacije se ne brišu tiho.
  Future<void> clearCache() => transaction(() async {
    await delete(storedProducts).go();
    await delete(storedOrders).go();
    await delete(storedProducers).go();
    await delete(shopRefreshes).go();
    await delete(signedInUsers).go();
  });
}
