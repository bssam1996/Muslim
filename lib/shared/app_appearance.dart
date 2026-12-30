import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/prayer_schedule.dart';
import 'celebration.dart';

class AppAppearance extends ChangeNotifier {
  AppAppearance(this.preferences)
    : _mode = ThemeMode.values.firstWhere(
        (value) => value.name == preferences.getString('app_theme_mode'),
        orElse: () => ThemeMode.system,
      );
  final SharedPreferences preferences;
  ThemeMode _mode;
  bool get automatic => preferences.getBool('automatic_celebrations') ?? true;
  Celebration? _today = Celebration.on(DateTime.now());
  Celebration? get celebration => automatic ? _today : null;
  DateTime? _calendarDate;
  String? _hijri;

  void updateCalendar(DateTime now, {String? hijri}) {
    final date = prayerDate(now);
    if (_calendarDate != date || hijri != null) {
      _hijri = hijri;
      _calendarDate = date;
    }
    final next = Celebration.on(now, hijri: _hijri);
    if (_today == next) return;
    _today = next;
    notifyListeners();
  }

  Future<bool> setAutomatic(bool value) async {
    if (!await preferences.setBool('automatic_celebrations', value)) {
      return false;
    }
    notifyListeners();
    return true;
  }

  ThemeMode get mode => _mode;

  Future<bool> setMode(ThemeMode value) async {
    if (value == _mode) return true;
    if (!await preferences.setString('app_theme_mode', value.name)) {
      return false;
    }
    _mode = value;
    notifyListeners();
    return true;
  }
}

class AppAppearanceScope extends InheritedNotifier<AppAppearance> {
  const AppAppearanceScope({
    super.key,
    required AppAppearance appearance,
    required super.child,
  }) : super(notifier: appearance);

  static AppAppearance? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppAppearanceScope>()
      ?.notifier;
}
