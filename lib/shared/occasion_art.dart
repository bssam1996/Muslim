part of 'festival_art.dart';

// All landmarks use the same centred 100-unit space as the prayer markers.
// The smaller, secondary motifs also appear in the repeating page pattern.
extension _OccasionArt on _Scene {
  static const cream = _Scene.cream;
  static const sun = _Scene.sun;
  static const ink = _Scene.ink;
  static const brass = Color(0xffdc8931);
  static const sand = Color(0xffffbd71);
  static const sienna = Color(0xffa34f34);
  static const dune = Color(0xffcf7543);
  static const jade = Color(0xff0b7757);
  static const sea = Color(0xff1687af);

  void occasionMotif(int index) {
    final motifs = switch (event) {
      Celebration.isra => [jerusalem, kaaba, moon],
      Celebration.arafah => [arafat, acacia, sunrise],
      Celebration.hijri => [camel, moon, palm],
      Celebration.ashura => [wave, sunrise, drop],
      Celebration.mawlid => [medina, rose, bud],
      _ => throw StateError('No occasion motif for $event'),
    };
    motifs[index]();
  }

  void moon() => crescent(0, 0, 40);

  void sunrise() {
    for (var i = 0; i < 12; i++) {
      final p = Offset.fromDirection(i * math.pi / 6);
      line(30 * p.dx, 30 * p.dy, 39 * p.dx, 39 * p.dy, brass, 4);
    }
    dot(0, 0, 23, sun);
    dot(-4, -4, 16, const Color(0xffffe6a1));
  }

  void kaaba() {
    for (final right in [false, true]) {
      at(-6, 0, 1, () {
        final x = right ? 45.0 : 30.0;
        path(
          Path()
            ..moveTo(0, -26)
            ..lineTo(x, -38)
            ..lineTo(x, 28)
            ..lineTo(0, 41)
            ..close(),
          right ? const Color(0xff222037) : const Color(0xff423956),
        );
        for (final y in [-13.0, -5.0, 32.0]) {
          line(0, y, x, y - 12, sun, y == -13 ? 5 : 1.6);
        }
        for (var i = 1; i <= 3; i++) {
          star(x * i / 4, 3 - 3.0 * i, 2.1, sun);
        }
        if (right) {
          box(9, 7, 13, 19, 1, brass);
          box(11, 8, 9, 16, 1, sun);
          line(15, 9, 15, 23, brass, 1);
        }
      }, flip: !right);
    }
    path(
      Path()
        ..moveTo(-36, -38)
        ..lineTo(9, -45)
        ..lineTo(39, -38)
        ..lineTo(-6, -26)
        ..close(),
      const Color(0xff564c67),
    );
  }

  void jerusalem() {
    // Gold dome above the octagonal, blue-tiled arcade.
    box(-27, -5, 54, 14, 1, cream);
    line(0, -43, 0, -30, sun, 2);
    dot(0, -42, 3, sun);
    dome(brass, sun);
    box(-43, 5, 86, 32, 2, const Color(0xff21567c));
    box(-23, 5, 46, 32, 0, const Color(0xff168db1));
    for (final x in [-34.0, -15.0, 0.0, 15.0, 34.0]) {
      box(x - 5, 16, 10, 21, 5, cream);
      box(x - 3, 19, 6, 19, 3, const Color(0xff183762));
      star(x, 11, 3, sun);
    }
    box(-44, 4, 88, 3, 1, const Color(0xff5ee5ea));
    box(-45, 34, 90, 4, 1, cream);
  }

  void dome(Color shadow, Color light) {
    path(
      Path()
        ..moveTo(-29, -3)
        ..cubicTo(-29, -44, 29, -44, 29, -3)
        ..close(),
      shadow,
    );
    path(
      Path()
        ..moveTo(-28, -3)
        ..cubicTo(-27, -39, 13, -47, 16, -3)
        ..close(),
      light,
    );
    path(
      Path()
        ..moveTo(-21, -13)
        ..quadraticBezierTo(-19, -22, -10, -26),
      cream,
      3,
    );
    box(-30, -5, 60, 4, 2, sun);
  }

  void arafat() {
    // Jabal al-Rahmah and its white pillar.
    box(-5, -43, 10, 31, 1, cream);
    box(1, -43, 4, 31, 0, const Color(0xffceaea0));
    box(-7, -45, 14, 4, 1, cream);
    box(-9, -20, 18, 6, 1, cream);
    path(
      Path()
        ..moveTo(-49, 36)
        ..lineTo(-40, 12)
        ..lineTo(-29, 8)
        ..lineTo(-17, -15)
        ..lineTo(10, -17)
        ..lineTo(26, -3)
        ..lineTo(29, 8)
        ..lineTo(41, 13)
        ..lineTo(49, 36)
        ..close(),
      sienna,
    );
    path(
      Path()
        ..moveTo(-48, 34)
        ..lineTo(-34, 8)
        ..lineTo(-27, 7)
        ..lineTo(-17, -15)
        ..lineTo(4, -17)
        ..lineTo(-5, 1)
        ..lineTo(7, 9)
        ..lineTo(-8, 34)
        ..close(),
      dune,
    );
    for (var i = 0; i < 23; i++) {
      final y = (i * 19 % 43) - 9.0;
      final x = (i * 37 % 101 - 50) * (.33 + y * .014);
      box(
        x - 6,
        y - 3,
        9.0 + i % 6,
        6,
        2,
        i % 3 == 0
            ? sand
            : i % 3 == 1
            ? const Color(0xff833b31)
            : const Color(0xffe49259),
      );
    }
    path(
      Path()
        ..moveTo(21, 34)
        ..lineTo(10, 24)
        ..lineTo(16, 17)
        ..lineTo(4, 12)
        ..lineTo(5, 4)
        ..lineTo(-4, 0)
        ..lineTo(-1, -11),
      cream,
      2,
    );
    oval(0, 36, 49, 4, brass);
  }

  void acacia() {
    path(
      Path()
        ..moveTo(-3, 38)
        ..lineTo(0, 0)
        ..lineTo(24, -18)
        ..moveTo(0, 5)
        ..lineTo(-23, -13),
      const Color(0xff67333a),
      6,
    );
    oval(0, -21, 34, 13, const Color(0xff749347));
    oval(-21, -14, 23, 10, leaf);
    oval(18, -11, 24, 9, leaf);
    oval(-11, -26, 16, 6, const Color(0xffadc04d));
  }

  void palm() {
    path(
      Path()
        ..moveTo(-9, 40)
        ..quadraticBezierTo(2, 2, 0, -18),
      sienna,
      8,
    );
    for (final sign in [-1.0, 1.0]) {
      at(0, -17, 1, () {
        for (var i = 0; i < 3; i++) {
          c.rotate(-.63);
          path(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(32, -3, 35, 26)
              ..quadraticBezierTo(24, 13, 0, 0),
            i.isEven ? jade : const Color(0xff63b884),
          );
        }
      }, flip: sign < 0);
      dot(6 * sign, -9, 5, brass);
    }
  }

  void camel() {
    const brown = Color(0xff814326);
    for (final x in [-26.0, -16.0, 8.0, 17.0]) {
      final dx = x < 0 ? -4.0 : 3.0;
      path(
        Path()
          ..moveTo(x, 7)
          ..lineTo(x - dx, 23)
          ..lineTo(x + dx, 39)
          ..relativeLineTo(4, 0),
        brown,
        4,
      );
    }
    path(
      Path()
        ..moveTo(-29, -5)
        ..quadraticBezierTo(-42, -7, -43, 14),
      brown,
      3,
    );
    path(
      Path()
        ..moveTo(-33, 0)
        ..cubicTo(-33, -17, -22, -8, -16, -23)
        ..quadraticBezierTo(-9, -36, 0, -23)
        ..quadraticBezierTo(6, -12, 17, -10)
        ..cubicTo(29, -7, 17, -40, 31, -40)
        ..lineTo(38, -40)
        ..quadraticBezierTo(52, -34, 45, -29)
        ..lineTo(35, -29)
        ..cubicTo(31, -16, 42, 11, 13, 13)
        ..lineTo(-22, 13)
        ..quadraticBezierTo(-34, 13, -33, 0),
      brass,
    );
    oval(29, -40, 3, 6, brass, -.6);
    dot(34, -35, 1.9, ink);
    path(
      Path()
        ..moveTo(-24, -14)
        ..quadraticBezierTo(-8, -4, 8, -14)
        ..lineTo(6, 2)
        ..lineTo(-7, 8)
        ..lineTo(-22, 2)
        ..close(),
      const Color(0xffb73d42),
    );
    line(-19, -3, -8, 2, cream, 2);
    line(-8, 2, 3, -3, cream, 2);
    dot(-8, -6, 3, sun);
    line(25, -19, 34, -17, cream, 3);
  }

  void drop() {
    path(
      Path()
        ..moveTo(0, -40)
        ..cubicTo(-9, -17, -31, -1, -25, 20)
        ..cubicTo(-13, 47, 16, 45, 25, 20)
        ..cubicTo(31, 0, 12, -12, 0, -40),
      const Color(0xff42c5cf),
    );
    path(
      Path()
        ..moveTo(-14, 3)
        ..quadraticBezierTo(-22, 21, -6, 26),
      cream,
      4,
    );
  }

  void wave() {
    path(
      Path()
        ..moveTo(-50, 40)
        ..lineTo(-50, -3)
        ..cubicTo(-30, -13, -32, -46, 5, -42)
        ..quadraticBezierTo(31, -39, 34, -13)
        ..cubicTo(-8, -31, 0, 29, 50, 36)
        ..lineTo(50, 40)
        ..close(),
      sea,
    );
    path(
      Path()
        ..moveTo(-50, 34)
        ..cubicTo(-18, 10, -45, -10, 3, -32)
        ..cubicTo(-21, -12, -25, 14, 18, 40)
        ..lineTo(-50, 40)
        ..close(),
      const Color(0xff165487),
    );
    path(
      Path()
        ..moveTo(-50, 5)
        ..cubicTo(-27, 0, -37, -47, 11, -40)
        ..cubicTo(-21, -37, -23, 10, -50, 16)
        ..close(),
      const Color(0xff47d9db),
    );
    path(
      Path()
        ..moveTo(-30, -22)
        ..cubicTo(-9, -61, 37, -42, 35, -11)
        ..quadraticBezierTo(26, -24, 15, -14)
        ..quadraticBezierTo(17, -23, 26, -24)
        ..quadraticBezierTo(8, -42, -30, -22),
      cream,
    );
    for (final x in [4.0, 17.0, 25.0, 40.0]) {
      dot(x, x * .79 + 2, 3, cream);
    }
    path(
      Path()
        ..moveTo(-40, 25)
        ..quadraticBezierTo(-31, 23, -25, 8),
      const Color(0xff83ede8),
      3,
    );
  }

  void medina() {
    // Fluted green dome with the slim minaret of the Prophet's Mosque.
    box(-39, -21, 10, 59, 1, cream);
    box(-36, -35, 4, 17, 1, cream);
    box(-41, -23, 14, 4, 1, sun);
    box(-42, -6, 16, 4, 1, sun);
    path(
      Path()
        ..moveTo(-39, -32)
        ..lineTo(-34, -46)
        ..lineTo(-29, -32)
        ..close(),
      jade,
    );
    at(11, 4, 1, () {
      line(0, -45, 0, -31, sun, 2);
      for (final y in [-44.0, -39.0, -34.0]) {
        dot(0, y, 2, sun);
      }
      dome(const Color(0xff055739), const Color(0xff21a666));
      for (final x in [-15.0, -6.0, 6.0, 15.0]) {
        path(
          Path()
            ..moveTo(0, -32)
            ..quadraticBezierTo(x, -27, x, -6),
          jade,
          1.5,
        );
      }
      box(-29, -1, 58, 18, 1, jade);
      for (var i = -3; i <= 3; i++) {
        box(i * 7.0 - 1.5, 2, 3, 7, 1.5, cream);
      }
    });
    box(-44, 16, 89, 22, 1, cream);
    box(-45, 13, 91, 4, 1, sun);
    for (var i = -3; i <= 3; i++) {
      box(i * 12.0 - 4, 21, 8, 17, 4, const Color(0xff27765f));
    }
  }

  void rose() {
    oval(26, 18, 22, 10, jade, -.63);
    oval(-24, 21, 21, 10, jade, .6);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      oval(
        19 * math.cos(angle),
        19 * math.sin(angle) - 3,
        16,
        14,
        i.isEven ? const Color(0xffff9a9e) : const Color(0xffffb7aa),
        angle,
      );
    }
    dot(0, -3, 23, const Color(0xffdc506c));
    path(
      Path()
        ..moveTo(-16, -8)
        ..cubicTo(-10, -27, 22, -22, 14, 1)
        ..cubicTo(10, 16, -12, 12, -8, -3)
        ..quadraticBezierTo(-6, -11, 4, -5),
      const Color(0xffffd4bc),
      4,
    );
  }

  void bud() {
    path(
      Path()
        ..moveTo(-20, 38)
        ..quadraticBezierTo(4, 20, 12, -13),
      jade,
      5,
    );
    oval(-14, 6, 9, 22, jade, -.64);
    oval(11, 21, 9, 22, const Color(0xff55a475), .97);
    at(11, -19, .56, rose);
  }

  void trail(double x, double y, double width, double height, double s) {
    for (var i = 0; i <= 20; i++) {
      final t = i / 20;
      final dx = x + width * t;
      final dy = y - height * (1 - (2 * t - 1) * (2 * t - 1));
      if (i % 5 == 0) {
        star(dx, dy, s * 5, cream);
      } else {
        dot(dx, dy, s * 1.55, sun);
      }
    }
  }

  void hills(double w, double h, double s, Color far, Color near) {
    path(
      Path()
        ..moveTo(0, h - 14 * s)
        ..cubicTo(.26 * w, h + 8 * s, .48 * w, h - 4 * s, .72 * w, h - 27 * s)
        ..quadraticBezierTo(w * .86, h - 53 * s, w, h - 27 * s)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      far,
    );
    path(
      Path()
        ..moveTo(0, h - 4 * s)
        ..quadraticBezierTo(w * .3, h - 22 * s, w * .62, h - 9 * s)
        ..quadraticBezierTo(w * .82, h + 5 * s, w, h - 26 * s)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      near,
    );
  }

  void occasionBanner(double w, double h, double s) {
    final wide = w > 560;
    // Anchor the detail along the bottom edge so larger text can grow upward.
    switch (event) {
      case Celebration.isra:
        hills(w, h, s, const Color(0xff805ea8), const Color(0xff392756));
        final start = wide ? w * .6 : w - 139 * s;
        trail(start, h - 64 * s, w - 56 * s - start, 39 * s, s);
        at(start, h - 37 * s, s * .61, kaaba);
        at(w - 57 * s, h - 52 * s, s * 1.1, jerusalem);
        crescent(w - 25 * s, h - 93 * s, 12 * s);
        for (var i = 0; i < 4; i++) {
          cloud(w - (17 + i * 49) * s, h - (i.isEven ? 6 : 0) * s, s * .96);
        }
      case Celebration.arafah:
        final x = w - 81 * s;
        dot(x - 39 * s, h - 78 * s, 30 * s, sun.withValues(alpha: .42));
        dot(x - 39 * s, h - 78 * s, 22 * s, cream);
        cloud(w - 33 * s, h - 86 * s, s * .7);
        if (wide) cloud(w * .58, h - 67 * s, s);
        hills(
          w,
          h,
          s,
          dark ? const Color(0xffbd6349) : sand,
          dark ? sienna : dune,
        );
        at(x, h - 56 * s, s * 1.2, arafat);
        at(w - 20 * s, h - 34 * s, s * .55, acacia);
        at(wide ? w * .7 : w - 150 * s, h - 27 * s, s * .44, acacia);
        if (wide) at(w * .64, h - 24 * s, s * .36, acacia);
        for (var i = 0; i < 33; i++) {
          final x = w - (i * 37 % (wide ? 335 : 168) + 4) * s;
          final y = h - (i * 19 % 17 + 3) * s;
          oval(x, y, 3 * s, 1.4 * s, sand);
        }
      case Celebration.hijri:
        hills(w, h, s, dark ? sienna : dune, dark ? dune : sand);
        crescent(w - 121 * s, h - 86 * s, 24 * s);
        at(w - 29 * s, h - 54 * s, s * .82, palm);
        at(w - 49 * s, h - 43 * s, s * .55, palm, flip: true);
        at(w - 92 * s, h - 41 * s, s * .68, camel);
        at(w - 143 * s, h - 34 * s, s * .49, camel);
        if (wide) {
          at(w * .55, h - 35 * s, s * .6, palm);
          at(w * .59, h - 29 * s, s * .46, palm);
          trail(w * .61, h - 29 * s, w * .39 - 179 * s, 13 * s, s * .6);
        }
      case Celebration.ashura:
        final x = w - 82 * s;
        final y = h - 57 * s;
        dot(x, y - 8 * s, 31 * s, sun.withValues(alpha: .25));
        dot(x, y - 8 * s, 23 * s, cream);
        path(
          Path()
            ..moveTo(x, y - 4 * s)
            ..lineTo(x + 62 * s, h)
            ..lineTo(x - 62 * s, h)
            ..close(),
          sand,
        );
        for (var i = 0; i < 6; i++) {
          line(
            x - (3 + 2.0 * i) * s,
            y + i * 9 * s,
            x + (3 + 2.0 * i) * s,
            y + i * 9 * s,
            cream,
            s * 2,
          );
        }
        // Carry the sea to the left edge without covering the heading.
        final shore = x - 110 * s;
        path(
          Path()
            ..moveTo(0, h - 14 * s)
            ..cubicTo(
              shore * .32,
              h + 9 * s,
              shore * .82,
              h - 4 * s,
              shore,
              h - 50 * s,
            )
            ..lineTo(x - 60 * s, h)
            ..lineTo(0, h)
            ..close(),
          sea,
        );
        at(x - 55 * s, h - 43 * s, s * 1.1, wave);
        at(x + 55 * s, h - 43 * s, s * 1.1, wave, flip: true);
        path(
          Path()
            ..moveTo(0, h - 6 * s)
            ..cubicTo(
              shore * .36,
              h - 18 * s,
              shore * .72,
              h + 12 * s,
              x - 67 * s,
              h - 26 * s,
            )
            ..lineTo(x - 40 * s, h)
            ..lineTo(0, h)
            ..close(),
          const Color(0xff165487),
        );
        path(
          Path()
            ..moveTo(0, h - 6 * s)
            ..cubicTo(
              shore * .36,
              h - 18 * s,
              shore * .72,
              h + 12 * s,
              x - 67 * s,
              h - 26 * s,
            ),
          const Color(0xff47d9db),
          3 * s,
        );
        for (final dx in [-21.0, 17.0, 28.0]) {
          at(x + dx * s, y - (dx < 0 ? 34 : 41) * s, s * .14, drop);
        }
      case Celebration.mawlid:
        hills(w, h, s, const Color(0xff3b946a), const Color(0xff094f41));
        for (double x = 10 * s; x < w - 160 * s; x += 47 * s) {
          at(x, h - 7 * s, s * .16, rose);
          oval(
            x + 16 * s,
            h - 6 * s,
            s * 6,
            s * 2,
            const Color(0xff89ca87),
            -.45,
          );
          oval(
            x + 29 * s,
            h - 6 * s,
            s * 6,
            s * 2,
            const Color(0xff89ca87),
            .45,
          );
        }
        at(w - 84 * s, h - 57 * s, s * 1.16, medina);
        for (final side in [true, false]) {
          final x = side ? w - 141 * s : w - 25 * s;
          at(x, h - 34 * s, s * .51, bud, flip: side);
          at(x, h - 16 * s, s * .54, rose);
          at(x + (side ? 22 : -22) * s, h - 10 * s, s * .35, rose);
        }
        crescent(w - 31 * s, h - 90 * s, 14 * s);
      default:
        throw StateError('No occasion panorama for $event');
    }
  }

  void occasionFrame(double w, double h, double s) {
    switch (event) {
      case Celebration.isra:
        at(37 * s, h - 41 * s, s * .72, kaaba);
        at(w - 42 * s, h - 44 * s, s * .83, jerusalem);
        for (final x in [38 * s, w - 38 * s]) {
          trail(x - 26 * s, 32 * s, 52 * s, 18 * s, s * .65);
        }
      case Celebration.arafah:
        at(38 * s, 35 * s, .64 * s, sunrise);
        at(39 * s, h - 31 * s, s * .73, acacia);
        at(w - 40 * s, h - 42 * s, s * .89, arafat);
        cloud(w - 63 * s, 24 * s, s * .52);
      case Celebration.hijri:
        at(37 * s, h - 49 * s, s * .85, palm);
        at(w - 44 * s, h - 35 * s, s * .76, camel);
        crescent(w - 54 * s, 24 * s, 17 * s);
      case Celebration.ashura:
        for (final left in [true, false]) {
          final x = left ? 32 * s : w - 32 * s;
          at(x, h - 29 * s, .89 * s, wave, flip: !left);
          at(x + (left ? 16 : -16) * s, 27 * s, s * .23, drop);
          at(x, 15 * s, s * .12, drop);
        }
      case Celebration.mawlid:
        at(w - 41 * s, h - 45 * s, s * .87, medina);
        at(33 * s, h - 55 * s, s * .92, bud);
        at(36 * s, h - 26 * s, s * .56, rose);
        at(15 * s, h - 13 * s, s * .31, rose);
      default:
        throw StateError('No occasion frame for $event');
    }
  }

  void occasionLandscape(double w, double h, double s) {
    switch (event) {
      case Celebration.isra:
        trail(w * .22, h * .72, w * .56, h * .54, s * .85);
        at(w * .16, h * .52, s * .51, kaaba);
        at(w * .84, h * .52, s * .6, jerusalem);
        crescent(w * .5, h * .62, h * .26);
      case Celebration.arafah:
        dot(w * .44, h * .4, .31 * h, sun);
        oval(w * .5, h * .85, w * .45, h * .13, sand);
        at(w * .5, h * .5, .54 * s, arafat);
        for (final x in [.19, .76, .83]) {
          at(w * x, h * .56, s * (x == .76 ? .27 : .37), acacia);
        }
      case Celebration.hijri:
        oval(w * .5, h * .87, w * .48, h * .11, sand);
        crescent(w * .49, h * .31, h * .23);
        for (final x in [.14, .8, .87]) {
          at(w * x, h * .48, s * (x == .8 ? .32 : .47), palm);
        }
        for (final x in [.32, .49, .66]) {
          at(w * x, h * .64, s * .32, camel);
        }
      case Celebration.ashura:
        dot(w * .5, h * .39, h * .29, sun);
        path(
          Path()
            ..moveTo(w * .5, h * .37)
            ..lineTo(w * .65, h * .94)
            ..lineTo(w * .35, h * .94)
            ..close(),
          sand,
        );
        for (final side in [1.0, -1.0]) {
          for (var i = 3; i >= 0; i--) {
            final k = .52 - .075 * i;
            at(
              w * (.5 + side * (.08 + .105 * i)),
              h * (.91 - .77 * k),
              s * k,
              wave,
              flip: side > 0,
            );
          }
        }
      case Celebration.mawlid:
        oval(w * .5, h * .83, w * .45, h * .08, jade);
        at(w * .5, h * .51, .56 * s, medina);
        for (final side in [1.0, -1.0]) {
          for (var i = 0; i < 3; i++) {
            at(
              w * (.5 + side * (.14 + .13 * i)),
              h * .59,
              s * .34,
              bud,
              flip: side < 0,
            );
            at(w * (.5 + side * (.19 + .13 * i)), h * .78, s * .25, rose);
          }
        }
      default:
        throw StateError('No occasion landscape for $event');
    }
  }
}
