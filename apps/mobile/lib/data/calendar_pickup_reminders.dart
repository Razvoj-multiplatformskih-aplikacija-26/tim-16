import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:pickup_calendar/pickup_calendar.dart';

final class CalendarPickupReminders implements PickupReminders {
  CalendarPickupReminders({EventCalendar? calendar, DateTime Function()? clock})
  : _calendar = calendar,
  _clock = clock ?? DateTime.now;

  final EventCalendar? _calendar;
  final DateTime Function() _clock;

  static CalendarEvent eventFor(Order order, {required String producerName, required DateTime now}) {
    final begin = DateTime(now.year, now.month, now.day + 1, 10);
    final lines = [for (final line in order.lines) '${line.productName} × ${line.quantity.value}'];
    return CalendarEvent(
    title: 'Preuzimanje porudžbine: $producerName',
    description: '${lines.join('\n')}\nPorudžbina ${order.id.value} (Svežko)',
    location: producerName,
    begin: begin,
    end: begin.add(const Duration(hours: 1)),
    );
  }

  @override
  Future<ReminderOutcome> remind(Order order, {required String producerName}) async {
   final event = eventFor(order, producerName: producerName, now: _clock());
   final calendar= _calendar ?? CalendarPlatform.instance;
   return switch (await calendar.add(event))
    {
     CalendarOutcome.opened => ReminderOutcome.opened,
     CalendarOutcome.noCalendarApp => ReminderOutcome.noCalendarApp,
     CalendarOutcome.unavailable => ReminderOutcome.unavailable,
    };
  }
  }