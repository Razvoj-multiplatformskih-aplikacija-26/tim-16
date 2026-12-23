import 'package:domain/domain.dart';

enum ReminderOutcome {
  opened,

  noCalendarApp,

  unavailable,
}

abstract interface class PickupReminders {
  Future<ReminderOutcome> remind(Order order, {required String producerName});
}

String reminderMessageOf(ReminderOutcome outcome) => switch (outcome) {
  ReminderOutcome.opened => 'Kalendar je otvoren. Sačuvajte podsetnik i prilagodite vreme preuzimanja.',
  ReminderOutcome.noCalendarApp => 'Na telefonu nema aplikacije za kalendar, pa podsetnik ne može da se doda.',
  ReminderOutcome.unavailable => 'Podsetnik u kalendaru nije dostupan na ovom uređaju.',
};