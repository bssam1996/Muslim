import 'package:dropdown_search/dropdown_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/shared/app_dropdown.dart';

import 'support/daily_use_test_host.dart';

void main() {
  initializeDailyUseTests();

  for (final brightness in Brightness.values) {
    testWidgets('native dropdown selection remains usable in $brightness RTL', (
      tester,
    ) async {
      var value = 5;
      var enabled = true;
      late StateSetter update;
      await pumpDailyPage(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return AppDropdown<int>(
                  label: 'Prayer_Reminder_Minutes'.tr(),
                  options: {5: '5 دقائق', 15: '15 دقيقة', 30: '30 دقيقة'},
                  value: value,
                  onChanged: enabled
                      ? (next) => setState(() => value = next!)
                      : null,
                );
              },
            ),
          ),
        ),
        brightness: brightness,
        locale: const Locale('ar', 'EG'),
        width: 320,
        scale: 3,
      );

      final field = find.byType(DropdownButtonFormField<int>);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.tap(find.text('15 دقيقة').last);
      await tester.pumpAndSettle();
      expect(value, 15);
      expect(tester.takeException(), isNull);

      update(() => enabled = false);
      await tester.pumpAndSettle();
      expect(
        tester.widget<DropdownButtonFormField<int>>(field).onChanged,
        isNull,
      );
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(value, 15);
    });
  }

  testWidgets('searchable dropdown filters by the display label', (
    tester,
  ) async {
    var value = 'default';
    await pumpDailyPage(
      tester,
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, setState) => AppDropdown<String>.search(
              label: 'Settings_Method'.tr(),
              options: const {
                'default': 'Default',
                'mwl': 'Muslim World League',
                'isna': 'Islamic Society of North America',
              },
              value: value,
              onChanged: (next) => setState(() => value = next!),
            ),
          ),
        ),
      ),
      width: 320,
      scale: 2,
      brightness: Brightness.dark,
    );

    final field = find.byType(DropdownSearch<String>);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final search = find.byType(TextField);
    await tester.enterText(search, 'no matching authority');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('Settings_Dropdown_No_Results'.tr()), findsOneWidget);
    await tester.enterText(search, 'world');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('Muslim World League'), findsOneWidget);
    expect(find.text('Islamic Society of North America'), findsNothing);
    await tester.tap(
      find
          .ancestor(
            of: find.text('Muslim World League'),
            matching: find.byType(InkResponse),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(value, 'mwl');
    expect(tester.takeException(), isNull);
  });
}
