import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../utils/homewidget_utils.dart';
import 'app_appearance.dart';
import 'app_theme.dart';

class AppearancePicker extends StatefulWidget {
  const AppearancePicker({super.key});
  @override
  State<AppearancePicker> createState() => _AppearancePickerState();
}

class _AppearancePickerState extends State<AppearancePicker> {
  bool _saving = false;

  Future<void> _save(Future<bool> Function() change) async {
    if (_saving) return;
    setState(() => _saving = true);
    var saved = false;
    try {
      saved = await change();
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Couldn't save data".tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appearance = AppAppearanceScope.maybeOf(context);
    if (appearance == null) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    return Card(
      color: palette.panel,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.small),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.small),
              child: Text(
                'Appearance_Title'.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            RadioGroup<ThemeMode>(
              groupValue: appearance.mode,
              onChanged: (value) {
                if (value != null) _save(() => appearance.setMode(value));
              },
              child: Column(
                children: [
                  for (final mode in ThemeMode.values)
                    RadioListTile<ThemeMode>(
                      key: ValueKey('appearance-${mode.name}'),
                      enabled: !_saving,
                      value: mode,
                      title: Text('Appearance_${mode.name}'.tr()),
                    ),
                ],
              ),
            ),
            SwitchListTile.adaptive(
              title: Text('Celebration_Themes'.tr()),
              subtitle: Text('Celebration_Themes_Help'.tr()),
              value: appearance.automatic,
              onChanged: _saving
                  ? null
                  : (value) => _save(() async {
                      final saved = await appearance.setAutomatic(value);
                      if (saved &&
                          !kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.android) {
                        await refreshWidgetOnly(
                          source: 'celebration appearance',
                        );
                      }
                      return saved;
                    }),
            ),
            if (_saving) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
