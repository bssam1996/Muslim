import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import 'celebration.dart';
import 'festival_art.dart';

class CelebrationBanner extends StatelessWidget {
  const CelebrationBanner({super.key, required this.celebration});
  final Celebration celebration;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 600;
      final dark = Theme.of(context).brightness == Brightness.dark;
      final lightSky =
          !dark &&
          (celebration == Celebration.adha ||
              celebration == Celebration.arafah);
      final colors = switch (celebration) {
        Celebration.adha =>
          dark
              ? const [Color(0xff132e52), Color(0xff295279)]
              : const [Color(0xffd9f2ff), Color(0xff8dd4f2)],
        Celebration.arafah =>
          dark
              ? const [Color(0xff412639), Color(0xffa94f3b)]
              : const [Color(0xffffefd4), Color(0xffffb476)],
        Celebration.isra when dark => const [
          Color(0xff1c1748),
          Color(0xff57367c),
        ],
        Celebration.hijri when dark => const [
          Color(0xff102639),
          Color(0xff24506a),
        ],
        Celebration.ashura when dark => const [
          Color(0xff0c203d),
          Color(0xff144459),
        ],
        Celebration.mawlid when dark => const [
          Color(0xff0e302a),
          Color(0xff205741),
        ],
        _ => [celebration.start, celebration.end],
      };
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        clipBehavior: Clip.antiAlias,
        constraints: BoxConstraints(minHeight: wide ? 148 : 122),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: colors,
          ),
        ),
        child: CustomPaint(
          painter: FestivalArt(
            celebration,
            FestivalSurface.banner,
            dark: dark,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              wide ? 36 : 18,
              24,
              bounds.maxWidth * .47,
              32,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Text(
                celebration.greeting.tr(),
                style: TextStyle(
                  color: lightSky ? const Color(0xff153e50) : Colors.white,
                  fontSize: wide ? 36 : 23,
                  fontWeight: FontWeight.w700,
                  height: 1.13,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
