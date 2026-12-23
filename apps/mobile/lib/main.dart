import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:svezko_app/repository/mock_data.dart';
import 'data/local/local_database.dart';
import 'data/local_first_sessions.dart';
import 'data/local_first_shop.dart';
import 'data/secure_token_store.dart';
import 'server_address.dart';
import 'session_gate.dart';
import 'data/calendar_pickup_reminders.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const useFake = bool.fromEnvironment('FAKE');
  final ShopRepository shop;
  final SessionRepository sessions;
  final ShopFeed feed;
  if (useFake) {
    shop = FakeShopRepository();
    sessions = FakeSessionRepository(demoBuyer);
    feed = OnlineShopFeed(repository: shop);
  } else {
    // Mobilna aplikacija radi bez mreže: ekrani čitaju iz lokalne baze,
    // a server samo osvežava njen sadržaj.
    final api = ApiClient(baseUrl: serverAddress(), tokens: const SecureTokenStore());
    final database = LocalDatabase(
      driftDatabase(
        name: 'svezko',
        native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
      ),
    );
    final server = HttpShopRepository(api);
    shop = server;
    sessions = LocalFirstSessions(remote: HttpSessionRepository(api), database: database);
    feed = LocalFirstShopFeed(server: server, sender: server, database: database);
  }
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ShopRepository>.value(value: shop),
        RepositoryProvider<ShopFeed>.value(value: feed),
        RepositoryProvider<SessionRepository>.value(value: sessions),
        RepositoryProvider<PickupReminders>.value(value: CalendarPickupReminders()),
      ],
      child: BlocProvider(
        create: (_) => SessionBloc(sessions: sessions, admits: canUseMobileApp)..add(const SessionRestoreRequested()),
        child: const SessionGate(),
      ),
    ),
  );
}
