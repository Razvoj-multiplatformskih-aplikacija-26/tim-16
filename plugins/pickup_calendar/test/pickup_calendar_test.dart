import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_calendar/pickup_calendar.dart';
import 'package:pickup_calendar/src/calendar_api.g.dart';

/// Ime kanala koje Pigeon generiše: paket.Api.metoda.
const channel = 'dev.flutter.pigeon.pickup_calendar.CalendarApi.addEvent';

/// Glumimo Kotlin: pamtimo šta je stiglo kroz kanal i vraćamo [answer].
List<CalendarEventMessage> answerOnChannel(AddEventResult answer) {
  final received = <CalendarEventMessage>[];
  const codec = CalendarApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, (message) async {
    final arguments = codec.decodeMessage(message)! as List<Object?>;
    received.add(arguments.single! as CalendarEventMessage);
    return codec.encodeMessage([answer]);
  });
  addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
  return received;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final event = CalendarEvent(
    title: 'Preuzimanje porudžbine o-1001',
    description: 'Domaće maline × 2',
    location: 'Gazdinstvo Petrović',
    begin: DateTime.utc(2026, 12, 24, 10),
    end: DateTime.utc(2026, 12, 24, 11),
  );

  test('događaj prolazi kroz kanal sa svim poljima, a odgovor Kotlina se vraća', () async {
    final received = answerOnChannel(AddEventResult.opened);

    expect(await ChannelCalendar().add(event), CalendarOutcome.opened);

    final sent = received.single;
    expect(sent.title, 'Preuzimanje porudžbine o-1001');
    expect(sent.location, 'Gazdinstvo Petrović');
    expect(sent.beginMillis, DateTime.utc(2026, 12, 24, 10).millisecondsSinceEpoch);
    expect(sent.endMillis, DateTime.utc(2026, 12, 24, 11).millisecondsSinceEpoch);
  });

  test('telefon bez aplikacije za kalendar', () async {
    answerOnChannel(AddEventResult.noCalendarApp);

    expect(await ChannelCalendar().add(event), CalendarOutcome.noCalendarApp);
  });

  test('na drugoj strani kanala niko ne sluša: nije dostupno, bez pucanja', () async {
    expect(await ChannelCalendar().add(event), CalendarOutcome.unavailable);
  });

  test('platforma bez implementacije kaže da nije dostupno', () async {
    UnavailableCalendar.registerWith();
    addTearDown(() => CalendarPlatform.instance = ChannelCalendar());

    expect(await CalendarPlatform.instance.add(event), CalendarOutcome.unavailable);
  });
}