import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svezko_app/widgets/connection_bar.dart';

import 'offline_test.dart' show FakeShopServer, honey, kupac1, orderOf, proizvodjac;

/// Lokalna baza sa podacima od juče u 20:15; server se može isključiti.
final class StoredFeed implements ShopFeed {
  StoredFeed(this.server);

  final FakeShopServer server;

  @override
  Future<void> cancelOrder(Order cancelled) async {}

  @override
  Future<void> acknowledge(String key) async {}

  @override
  Stream<ShopSnapshot?> watch() => Stream.value(
    ShopSnapshot(
      products: [honey()],
      orders: [orderOf('o1', const Pending())],
      producers: const [proizvodjac],
      refreshedAt: DateTime(2026, 12, 16, 20, 15),
    ),
  );

  @override
  Future<ShopSnapshot> refresh() async {
    await server.loadOrders();
    return (await watch().first)!;
  }

  @override
  Future<void> keepOrder(Order order) async {}
}

void main() {
  Future<void> pumpBar(WidgetTester tester, FakeShopServer server) async {
    final bloc = ShopBloc(repository: server, feed: StoredFeed(server), currentUser: kupac1)
      ..add(const LoadShopDataEvent());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider.value(
            value: bloc,
            child: ConnectionBar(now: () => DateTime(2026, 12, 17, 9)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('bez mreže: poslednji podaci, od kada su i zašto nisu osveženi', (tester) async {
    final server = FakeShopServer(const [])..reachable = false;
    await pumpBar(tester, server);

    expect(find.text('Van mreže'), findsOneWidget);
    expect(
      find.text('Nema veze sa serverom. Proverite internet. Prikazani su podaci od 16.12.2026. 20:15.'),
      findsOneWidget,
    );
    expect(find.text('Pokušaj ponovo'), findsOneWidget);

    server.reachable = true;
    await tester.tap(find.text('Pokušaj ponovo'));
    await tester.pumpAndSettle();

    expect(find.text('Na mreži · osveženo 16.12.2026. 20:15'), findsOneWidget);
    expect(find.text('Pokušaj ponovo'), findsNothing);
  });
}
