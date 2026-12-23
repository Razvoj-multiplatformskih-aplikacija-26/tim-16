import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'pickup_calendar.dart';

/// Veb registruje plugin drugačije od ostalih platformi, ali ishod je isti:
/// kalendar nije dostupan.
final class UnavailableCalendarWeb {
  static void registerWith(Registrar registrar) => UnavailableCalendar.registerWith();
}