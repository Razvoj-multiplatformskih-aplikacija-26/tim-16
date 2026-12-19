import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svezko_app/app.dart';
import 'package:svezko_app/route.dart';
import 'package:svezko_app/widgets/rejected_cancellations.dart';

import 'offline_test.dart' show FakeShopServer, honey, kupac1, orderOf, proizvodjac;

/// Lokalna baza u kojoj otkazivanje porudžbine o1 čeka da kupac pročita razlog.
final class FeedWithRejection implements ShopFeed {
  FeedWithRejection(DomainError? reason) {
    _changes.add(_snapshot([RejectedCancellation(key: 'k-1', orderId: const OrderId('o1'), reason: reason)]));
  }

  final _changes = StreamController<ShopSnapshot?>();

  ShopSnapshot _snapshot(List<RejectedCancellation> rejections) => ShopSnapshot(
    products: [honey()],
    orders: [orderOf('o1', const Preparing())],
    producers: const [proizvodjac],
    refreshedAt: DateTime(2026, 12, 20, 9),
    rejections: rejections,
  );

  @override
  Stream<ShopSnapshot?> watch() => _changes.stream;

  @override
  Future<ShopSnapshot> refresh() async => throw const RepositoryUnavailable('Nema veze sa serverom.');

  @override
  Future<void> keepOrder(Order order) async {}

  @override
  Future<void> cancelOrder(Order cancelled) async {}

  @override
  Future<void> acknowledge(String key) async {
    if (key == 'k-1') _changes.add(_snapshot(const []));
  }
}

void main() {
  testWidgets('aplikacija pokrenuta bez mreže kaže šta nije otkazano i zašto, dok kupac ne potvrdi', (tester) async {
    final bloc = ShopBloc(
      repository: FakeShopServer(const []),
      feed: FeedWithRejection(const CancellationNotAllowed(Preparing())),
      currentUser: kupac1,
    )..add(const LoadShopDataEvent());
    addTearDown(bloc.close);
    appRouter.go('/orders');
    await tester.pumpWidget(BlocProvider.value(value: bloc, child: const SvezkoApp()));
    await tester.pumpAndSettle();

    final message = find.text(
      'Porudžbina „Bagremov med“ nije otkazana. Proizvođač je u međuvremenu počeo da je priprema. '
      'Za dogovor se javite proizvođaču: Gazdinstvo Petrović.',
    );
    expect(message, findsOneWidget);

    // Poruka ostaje i na drugom ekranu, dok je kupac ne potvrdi.
    await tester.tap(find.text('Otvori porudžbinu'));
    await tester.pumpAndSettle();
    expect(find.text('Stavke'), findsOneWidget);
    expect(message, findsOneWidget);

    await tester.tap(find.text('U redu'));
    await tester.pumpAndSettle();
    expect(message, findsNothing);
  });

  test('svaki razlog ima poruku bez tehničkog teksta, i onaj koji aplikacija ne poznaje', () {
    final state = ShopLoaded(
      products: const [],
      orders: [orderOf('o1', const Preparing())],
      producers: {proizvodjac.id: proizvodjac},
    );
    String messageOf(DomainError? reason, {String order = 'o1'}) =>
        rejectionMessage(RejectedCancellation(key: 'k', orderId: OrderId(order), reason: reason), state);

    expect(
      messageOf(CancellationNotAllowed(Shipped(shippedAt: DateTime.utc(2026, 12, 20)))),
      contains('Proizvođač ju je u međuvremenu poslao.'),
    );
    expect(messageOf(const CancellationNotAllowed(Delivered())), contains('U međuvremenu je isporučena.'));
    expect(messageOf(null), contains('Server nije prihvatio otkazivanje.'));
    expect(
      messageOf(const OrderNotFound(OrderId('o9')), order: 'o9'),
      'Porudžbina nije otkazana. Porudžbina nije pronađena.',
    );
  });
}
