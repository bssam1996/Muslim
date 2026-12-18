import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the language of the religious guides independent of app localization.
class ReadingLanguageScope extends StatefulWidget {
  const ReadingLanguageScope({super.key, required this.child});

  final Widget child;
  static const preferenceKey = 'religious_reading.language';

  // Routes have their own scope but use the same preferences cache. Notify
  // earlier routes too when the choice changes in a reader or another guide.
  static final _revision = ValueNotifier<int>(0);

  static bool arabicOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ReadingLanguage>()?.arabic ??
      Localizations.localeOf(context).languageCode == 'ar';

  @override
  State<ReadingLanguageScope> createState() => _ReadingLanguageScopeState();
}

class _ReadingLanguageScopeState extends State<ReadingLanguageScope> {
  late final _preferences = SharedPreferences.getInstance();
  bool? _temporaryChoice;

  Future<void> _choose(SharedPreferences? preferences, bool arabic) async {
    try {
      final saved = preferences?.setString(
        ReadingLanguageScope.preferenceKey,
        arabic ? 'ar' : 'en',
      );
      if (preferences == null) setState(() => _temporaryChoice = arabic);
      ReadingLanguageScope._revision.value++;
      if (saved == null || !await saved) {
        throw StateError('Could not save reading language');
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            arabic
                ? 'تعذر حفظ لغة القراءة.'
                : 'Could not save the reading language.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_ReadingLanguage>() !=
        null) {
      return widget.child;
    }
    return FutureBuilder<SharedPreferences>(
      future: _preferences,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return ValueListenableBuilder<int>(
          valueListenable: ReadingLanguageScope._revision,
          builder: (context, _, child) {
            final saved = snapshot.data?.get(
              ReadingLanguageScope.preferenceKey,
            );
            final arabic = switch (saved) {
              'ar' => true,
              'en' => false,
              _ =>
                _temporaryChoice ??
                    Localizations.localeOf(context).languageCode == 'ar',
            };
            return _ReadingLanguage(
              arabic: arabic,
              onChanged: (value) => _choose(snapshot.data, value),
              child: Directionality(
                textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
            );
          },
          child: widget.child,
        );
      },
    );
  }
}

class _ReadingLanguage extends InheritedWidget {
  const _ReadingLanguage({
    required this.arabic,
    required this.onChanged,
    required super.child,
  });

  final bool arabic;
  final ValueChanged<bool> onChanged;

  @override
  bool updateShouldNotify(_ReadingLanguage oldWidget) =>
      arabic != oldWidget.arabic;
}

/// Both language names stay recognizable in either reading direction.
class ReadingLanguagePicker extends StatelessWidget {
  const ReadingLanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context
        .dependOnInheritedWidgetOfExactType<_ReadingLanguage>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  language.arabic ? 'لغة القراءة' : 'Reading language',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (arabic, label) in [
                (true, 'العربية'),
                (false, 'English'),
              ])
                ChoiceChip(
                  key: ValueKey('reading-language-${arabic ? 'ar' : 'en'}'),
                  label: Text(label),
                  selected: language.arabic == arabic,
                  onSelected: (selected) {
                    if (selected) language.onChanged(arabic);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
