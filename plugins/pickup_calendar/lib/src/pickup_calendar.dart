import 'package:flutter/services.dart';

import 'calendar_api.g.dart';

/// Događaj koji aplikacija hoće u kalendar, sa običnim Dart tipovima.
final class CalendarEvent {
  const CalendarEvent({
    required this.title,
    required this.description,
    required this.location,
    required this.begin,
    required this.end,
  });

  final String title;
  final String description;
  final String location;
  final DateTime begin;
  final DateTime end;
}

/// Šta se desilo kada je aplikacija tražila da doda događaj.
enum CalendarOutcome {
  opened,

  noCalendarApp,

  unavailable,
}

abstract interface class EventCalendar {
  Future<CalendarOutcome> add(CalendarEvent event);
}

abstract final class CalendarPlatform {
  static EventCalendar instance = ChannelCalendar();
}

//Android
final class ChannelCalendar implements EventCalendar {
  ChannelCalendar({CalendarApi? api}) : _api = api ?? CalendarApi();

  final CalendarApi _api;

  @override
  Future<CalendarOutcome> add(CalendarEvent event) async {
    final message= CalendarEventMessage(title: event.title, description: event.description, location: event.location, beginMillis: event.begin.millisecondsSinceEpoch, endMillis: event.end.millisecondsSinceEpoch,);
    try {
      return switch(await _api.addEvent(message))
          {
        AddEventResult.opened => CalendarOutcome.opened,
        AddEventResult.noCalendarApp => CalendarOutcome.noCalendarApp,
      };
    } on PlatformException {
      return CalendarOutcome.unavailable;
    }
  }
}

/// iOS, macOS, Windows, Linux i veb: nativne implementacije nema.
final class UnavailableCalendar implements EventCalendar {
  /// Flutter ovo poziva sam pri pokretanju (dartPluginClass u pubspec.yaml).
  static void registerWith() => CalendarPlatform.instance = UnavailableCalendar();

  @override
  Future<CalendarOutcome> add(CalendarEvent event) async => CalendarOutcome.unavailable;
}