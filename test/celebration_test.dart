import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/shared/app_appearance.dart';
import 'package:muslim/shared/app_theme.dart';
import 'package:muslim/shared/celebration.dart';
import 'package:muslim/shared/festival_art.dart';
import 'package:muslim/shared/festival_page_body.dart';
import 'package:muslim/shared/home_action_grid.dart';
import 'package:muslim/shared/prayer_countdown.dart';
import 'package:muslim/shared/prayer_time_row.dart';
import 'package:muslim/shared/celebration_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/daily_use_test_host.dart';

void main() {
  initializeDailyUseTests();

  test(
    'celebration boundaries follow the prayer calendar and have an offline fallback',
    () {
      final date = DateTime(2027, 2, 22);
      expect(Celebration.on(date), Celebration.ramadan);
      for (final day in ['01-09', '29-09', '30-09']) {
        expect(Celebration.on(date, hijri: '$day-1448'), Celebration.ramadan);
      }
      for (final day in ['01-10', '02-10', '03-10']) {
        expect(Celebration.on(date, hijri: '$day-1448'), Celebration.fitr);
      }
      for (final day in ['10-12', '11-12', '12-12', '13-12']) {
        expect(Celebration.on(date, hijri: '$day-1448'), Celebration.adha);
      }
      for (final day in [
        '29-08',
        '04-10',
        '08-12',
        '14-12',
        '26-07',
        '28-07',
        '02-01',
        '09-01',
        '11-01',
        '11-03',
        '13-03',
      ]) {
        expect(Celebration.on(date, hijri: '$day-1448'), isNull);
      }
    },
  );

  test(
    'automatic appearance preserves user brightness and resets after Eid',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final appearance = AppAppearance(prefs);
      await appearance.setMode(ThemeMode.dark);
      appearance.updateCalendar(DateTime(2027, 3, 11), hijri: '03-10-1448');
      expect(appearance.celebration, Celebration.fitr);
      await appearance.setAutomatic(false);
      expect(appearance.celebration, isNull);
      expect(AppAppearance(prefs).automatic, isFalse);
      await appearance.setAutomatic(true);
      expect(appearance.celebration, Celebration.fitr);
      appearance.updateCalendar(DateTime(2027, 3, 12));
      expect(appearance.celebration, isNull);
      expect(appearance.mode, ThemeMode.dark);
      appearance.dispose();
    },
  );

  test(
    'offline calendar rolls from Arafah into Eid and ends one-day themes',
    () {
      for (final (date, event) in [
        (DateTime(2027, 1, 5), Celebration.isra),
        (DateTime(2027, 5, 15), Celebration.arafah),
        (DateTime(2027, 6, 6), Celebration.hijri),
        (DateTime(2027, 6, 15), Celebration.ashura),
        (DateTime(2027, 8, 14), Celebration.mawlid),
      ]) {
        expect(Celebration.on(date), event);
        expect(Celebration.on(date.subtract(const Duration(days: 1))), isNull);
        expect(
          Celebration.on(date.add(const Duration(days: 1))),
          event == Celebration.arafah ? Celebration.adha : null,
        );
      }
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'festival artwork follows the date across surfaces in $brightness',
      (tester) async {
        final clock = ValueNotifier(DateTime.now());
        addTearDown(clock.dispose);
        final appearance = await pumpDailyPage(
          tester,
          Scaffold(
            appBar: AppBar(title: const Text('Muslim')),
            body: FestivalPageBody(
              child: ListView(
                children: [
                  PrayerCountdown(
                    name: 'Asr',
                    time: clock.value.add(const Duration(hours: 1)),
                    clock: clock,
                    displayTime: '16:20',
                  ),
                  const PrayerTimeRow(
                    label: 'Asr',
                    time: '16:20',
                    selected: true,
                  ),
                  SizedBox(
                    height: 108,
                    child: HomeActionTile(
                      title: 'Reading',
                      assetPath: '',
                      icon: Icons.book,
                      styled: true,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          scale: 1,
          brightness: brightness,
          locale: brightness == Brightness.light
              ? const Locale('en', 'US')
              : const Locale('ar', 'EG'),
        );
        Iterable<FestivalArt> artwork() => tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((widget) => widget.painter)
            .whereType<FestivalArt>();
        for (final (date, event) in [
          ('27-07-1448', Celebration.isra),
          ('09-12-1448', Celebration.arafah),
          ('01-01-1449', Celebration.hijri),
          ('10-01-1449', Celebration.ashura),
          ('12-03-1449', Celebration.mawlid),
          ('15-09-1448', Celebration.ramadan),
          ('01-10-1448', Celebration.fitr),
          ('10-12-1448', Celebration.adha),
        ]) {
          appearance.updateCalendar(clock.value, hijri: date);
          await tester.pumpAndSettle();
          expect(
            artwork().map((art) => art.surface),
            containsAll([
              FestivalSurface.paper,
              FestivalSurface.tile,
              FestivalSurface.countdown,
              FestivalSurface.marker,
            ]),
          );
          expect(
            artwork().every(
              (art) =>
                  art.event == event &&
                  art.dark == (brightness == Brightness.dark),
            ),
            isTrue,
          );
          expect(tester.takeException(), isNull);
        }
        await appearance.setAutomatic(false);
        await tester.pumpAndSettle();
        expect(artwork(), isEmpty);
      },
    );
  }

  for (final locale in [const Locale('en', 'US'), const Locale('ar', 'EG')]) {
    testWidgets('seasonal colors and banners fit large type in $locale', (
      tester,
    ) async {
      final appearance = await pumpDailyPage(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                for (final event in Celebration.values)
                  CelebrationBanner(celebration: event),
              ],
            ),
          ),
        ),
        scale: 2.5,
        locale: locale,
      );
      appearance.updateCalendar(DateTime.now(), hijri: '10-12-1448');
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(CelebrationBanner).first);
      expect(AppPalette.of(context).accent, Celebration.adha.start);
      expect(tester.takeException(), isNull);
    });
  }
}
