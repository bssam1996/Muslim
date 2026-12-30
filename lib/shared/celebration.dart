import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

enum Celebration {
  isra(
    'Isra_Greeting',
    Color(0xff452775),
    Color(0xff7551a0),
    Color(0xffffda90),
  ),
  arafah(
    'Arafah_Greeting',
    Color(0xff87422e),
    Color(0xffad5534),
    Color(0xffffd599),
  ),
  hijri(
    'Hijri_Greeting',
    Color(0xff184956),
    Color(0xff386584),
    Color(0xffffce7b),
  ),
  ashura(
    'Ashura_Greeting',
    Color(0xff114772),
    Color(0xff0b657b),
    Color(0xffacedfa),
  ),
  mawlid(
    'Mawlid_Greeting',
    Color(0xff165740),
    Color(0xff45745e),
    Color(0xffffc3bb),
  ),
  ramadan(
    'Ramadan_Greeting',
    Color(0xff273573),
    Color(0xff125967),
    Color(0xffffd789),
  ),
  fitr(
    'Fitr_Greeting',
    Color(0xff006052),
    Color(0xff167770),
    Color(0xffffdf95),
  ),
  adha(
    'Adha_Greeting',
    Color(0xff235a4b),
    Color(0xff60abc6),
    Color(0xffffdf8b),
  );

  const Celebration(this.greeting, this.start, this.end, this.gold);
  final String greeting;
  final Color start;
  final Color end;
  final Color gold;

  static Celebration? fromHijri(int month, int day) => switch (month) {
    7 when day == 27 => isra,
    12 when day == 9 => arafah,
    1 when day == 1 => hijri,
    1 when day == 10 => ashura,
    3 when day == 12 => mawlid,
    9 when day >= 1 && day <= 30 => ramadan,
    10 when day >= 1 && day <= 3 => fitr,
    12 when day >= 10 && day <= 13 => adha,
    _ => null,
  };

  // Prefer the same adjusted Hijri date as the prayer table. On first
  // launch or without location data, fall back to the offline calendar.
  static Celebration? on(DateTime date, {String? hijri}) {
    final parts = hijri?.split('-');
    if (parts != null && parts.length == 3) {
      final day = int.tryParse(parts[0]) ?? 0;
      final month = int.tryParse(parts[1]) ?? 0;
      if (day >= 1 && day <= 30 && month >= 1 && month <= 12) {
        return fromHijri(month, day);
      }
    }
    if (date.year < 1938 || date.year > 2076) return null;
    final local = HijriCalendar.fromDate(date);
    return fromHijri(local.hMonth, local.hDay);
  }

  ColorScheme colors(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    if (this == adha) {
      return ColorScheme.fromSeed(
        seedColor: start,
        brightness: brightness,
      ).copyWith(
        surface: dark ? const Color(0xff0d2331) : const Color(0xfff6f8e9),
        surfaceContainer: dark
            ? const Color(0xff183747)
            : const Color(0xfffffff8),
        secondary: dark ? gold : start,
        secondaryContainer: dark
            ? const Color(0xff214a50)
            : const Color(0xffdcf0da),
        onSecondaryContainer: dark ? gold : start,
        onSurfaceVariant: dark
            ? const Color(0xffc6dedc)
            : const Color(0xff3e574e),
      );
    }
    Color tint(Color base, double amount) => Color.lerp(base, start, amount)!;
    return ColorScheme.fromSeed(
      seedColor: start,
      brightness: brightness,
    ).copyWith(
      surface: dark
          ? tint(const Color(0xff100e1b), .29)
          : tint(Colors.white, .055),
      surfaceContainer: dark
          ? tint(const Color(0xff1b1b28), .42)
          : Colors.white,
      secondary: dark ? gold : start,
      secondaryContainer: dark
          ? tint(const Color(0xff302536), .48)
          : tint(Colors.white, .14),
      onSecondaryContainer: dark ? gold : start,
    );
  }
}
