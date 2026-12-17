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

@DriftDatabase(tables: [StoredProducts, StoredOrders, StoredProducers, ShopRefreshes, SignedInUsers])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  /// Briše sve podatke prijave sa uređaja.
  Future<void> clear() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
