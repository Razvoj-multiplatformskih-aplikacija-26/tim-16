import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/calendar_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/svezko/pickup_calendar/CalendarApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.svezko.pickup_calendar'),
  ),
)

class CalendarEventMessage {
  CalendarEventMessage({
    required this.title,
    required this.description,
    required this.location,
    required this.beginMillis,
    required this.endMillis,
  });

  String title;
  String description;
  String location;

  int beginMillis;
  int endMillis;

}

/// Šta je Kotlin uradio.
enum AddEventResult {
  /// Kalendar je otvoren sa popunjenim događajem; korisnik ga čuva.
  opened,

  /// Na telefonu nema aplikacije koja ume da doda događaj.
  noCalendarApp,
}

@HostApi()
abstract class CalendarApi {
  AddEventResult addEvent(CalendarEventMessage event);
}