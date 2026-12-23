import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_calendar/pickup_calendar.dart';
import 'package:svezko_app/data/calendar_pickup_reminders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:svezko_app/widgets/pickup_reminder_button.dart';

/// Lažni kalendar: pamti događaje i vraća unapred zadat ishod.
final class RecordingCalendar implements EventCalendar {
  RecordingCalendar(this.answer);

  final CalendarOutcome answer;
  final events = <CalendarEvent>[];

  @override
  Future<CalendarOutcome> add(CalendarEvent event) async {
    events.add(event);
    return answer;
  }
}

Order pickupOrder() => Order(
  id: const OrderId('o-1001'),
  buyerId: const UserId('kupac1'),
  producerId: const UserId('pr-1'),
  lines: [
    OrderLine(
      productId: const ProductId('p1'),
      productName: 'Domaće maline',
      unitPrice: Price.parse(150).valueOrNull!,
      quantity: Quantity.parse(2, available: 10).valueOrNull!,
    ),
  ],
  status: const Pending(),
  createdAt: DateTime.utc(2026, 12, 23, 9),
  method: DeliveryMethod.pickup,
);

/// Lažni port, kao na iOS-u ili vebu: mogućnost ne postoji.
final class UnavailableReminders implements PickupReminders {
  @override
  Future<ReminderOutcome> remind(Order order, {required String producerName}) async => ReminderOutcome.unavailable;
}

void main() {
  test('porudžbina postaje događaj: kod koga, šta i sutra od 10 do 11 h', () async {
    final calendar = RecordingCalendar(CalendarOutcome.opened);
    final reminders = CalendarPickupReminders(calendar: calendar, clock: () => DateTime(2026, 12, 31, 18));

    final outcome = await reminders.remind(pickupOrder(), producerName: 'Gazdinstvo Petrović');

    expect(outcome, ReminderOutcome.opened);
    final event = calendar.events.single;
    expect(event.title, 'Preuzimanje porudžbine: Gazdinstvo Petrović');
    expect(event.description, contains('Domaće maline × 2'));
    expect(event.location, 'Gazdinstvo Petrović');
    expect(event.begin, DateTime(2027, 1, 1, 10), reason: 'sutra, i preko kraja godine');
    expect(event.end, DateTime(2027, 1, 1, 11));
  });

  test('ishodi plugina postaju ishodi porta', () async {
    for (final (plugin, port) in [
      (CalendarOutcome.noCalendarApp, ReminderOutcome.noCalendarApp),
      (CalendarOutcome.unavailable, ReminderOutcome.unavailable),
    ]) {
      final reminders = CalendarPickupReminders(calendar: RecordingCalendar(plugin));
      expect(await reminders.remind(pickupOrder(), producerName: 'X'), port);
    }
  });

  testWidgets('na uređaju bez kalendara aplikacija radi i kaže da mogućnost nije dostupna', (tester) async {
    await tester.pumpWidget(
      RepositoryProvider<PickupReminders>.value(
        value: UnavailableReminders(),
        child: MaterialApp(
          home: Scaffold(body: PickupReminderButton(order: pickupOrder(), producerName: 'Gazdinstvo Petrović')),
        ),
      ),
    );

    await tester.tap(find.text('Dodaj u kalendar'));
    await tester.pump();

    expect(find.text('Podsetnik u kalendaru nije dostupan na ovom uređaju.'), findsOneWidget);
  });

  test('dugme se vidi samo za preuzimanje koje još predstoji', () {
    expect(PickupReminderButton.showsFor(pickupOrder()), isTrue);
  });
}