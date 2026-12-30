import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'celebration.dart';

part 'occasion_art.dart';

enum FestivalSurface { banner, countdown, paper, tile, marker, landscape, trim }

/// Artwork is painted behind content. Only the banner and landscape have a
/// horizon. The countdown leaves its middle clear for the advancing clock.
class FestivalArt extends CustomPainter {
  const FestivalArt(
    this.event,
    this.surface, {
    required this.dark,
    this.rtl = false,
    this.variant = 0,
  });
  final Celebration event;
  final FestivalSurface surface;
  final bool dark;
  final bool rtl;
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final art = _Scene(canvas, event, dark);
    final w = size.width;
    final h = size.height;
    switch (surface) {
      case FestivalSurface.banner:
        art.panorama(w, h);
      case FestivalSurface.countdown:
        final scale = math.min(w / 360, h / 110);
        art.frame(w, h, scale);
      case FestivalSurface.paper:
        art.wallpaper(w, h);
      case FestivalSurface.tile:
        final scale = math.min(1.0, math.min(w / 170, h / 100));
        art.at(
          w - 29 * scale,
          h - 16 * scale,
          .34 * scale,
          () => art.motif(variant),
        );
        art.at(w - 56 * scale, h - 11 * scale, .12 * scale, () => art.motif(2));
      case FestivalSurface.marker:
        art.at(w / 2, h / 2, math.min(w, h) / 100, () => art.motif(variant));
      case FestivalSurface.landscape:
        art.landscape(w, h);
      case FestivalSurface.trim:
        art.trim(w, h);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FestivalArt old) =>
      old.event != event ||
      old.surface != surface ||
      old.dark != dark ||
      old.rtl != rtl ||
      old.variant != variant;
}

class _Scene {
  _Scene(this.c, this.event, this.dark);
  final Canvas c;
  final Celebration event;
  final bool dark;
  static const cream = Color(0xfffff4d9);
  static const sun = Color(0xffffcf65);
  static const coral = Color(0xffff8266);
  static const mint = Color(0xff62d8bd);
  static const ink = Color(0xff24354b);
  Color get accent => dark ? event.gold : event.start;
  Color get grass => dark ? const Color(0xff22615d) : const Color(0xff559549);
  Color get leaf => dark ? const Color(0xff56a17a) : const Color(0xff206747);

  void at(
    double x,
    double y,
    double scale,
    VoidCallback draw, {
    bool flip = false,
  }) {
    c.save();
    c.translate(x, y);
    c.scale(flip ? -scale : scale, scale);
    draw();
    c.restore();
  }

  void oval(
    double x,
    double y,
    double rx,
    double ry,
    Color color, [
    double tilt = 0,
  ]) {
    c.save();
    c.translate(x, y);
    c.rotate(tilt);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
      Paint()..color = color,
    );
    c.restore();
  }

  void dot(double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = color);
  void box(
    double x,
    double y,
    double w,
    double h,
    double radius,
    Color color,
  ) => c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius)),
    Paint()..color = color,
  );
  void path(Path p, Color color, [double stroke = 0]) => c.drawPath(
    p,
    Paint()
      ..color = color
      ..style = stroke == 0 ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke,
  );
  void line(
    double x,
    double y,
    double a,
    double b,
    Color color,
    double width,
  ) => path(
    Path()
      ..moveTo(x, y)
      ..lineTo(a, b),
    color,
    width,
  );

  void star(double x, double y, double r, Color color) {
    path(
      Path()
        ..moveTo(x - r, y)
        ..quadraticBezierTo(x, y, x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y),
      color,
    );
  }

  void crescent(double x, double y, double r) {
    path(
      Path()
        ..moveTo(x + r * .35, y - r)
        ..cubicTo(
          x - r * 1.4,
          y - r * .88,
          x - r * .7,
          y + r * 1.65,
          x + r,
          y + r * .48,
        )
        ..cubicTo(
          x + r * .08,
          y + r * .66,
          x - r * .44,
          y - r * .45,
          x + r * .35,
          y - r,
        ),
      sun,
    );
    star(x + r * .66, y - r * .43, r * .34, cream);
  }

  void flower({Color petals = cream}) {
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      oval(21 * math.cos(a), 21 * math.sin(a), 18, 10, petals, a);
    }
    dot(0, 0, 11, const Color(0xffffa535));
  }

  void sprig() {
    path(
      Path()
        ..moveTo(-15, 39)
        ..quadraticBezierTo(6, 15, 10, -22),
      leaf,
      4,
    );
    oval(-11, 8, 9, 19, leaf, -.65);
    oval(13, 13, 9, 18, leaf, .97);
    at(11, -23, .5, () => flower(petals: sun));
  }

  void sheep({bool ram = false}) {
    const wool = Color(0xfffff9e9);
    const shadow = Color(0xffd6d5bf);
    const face = Color(0xff293747);
    // Hooves, fleece and a shaded scalloped hem.
    for (final x in [-24.0, -14.0, 9.0, 18.0]) {
      box(x, 13, 6, 23, 3, face);
    }
    dot(-36, -2, 8, shadow);
    oval(-5, 0, 32, 24, shadow);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final x = -5 + 26 * math.cos(a);
      final y = 18 * math.sin(a);
      dot(x, y, 10, shadow);
      dot(x, y - 3, 9.7, wool);
    }
    oval(-5, -4, 29, 21, wool);
    for (final x in [-24.0, -10.0, 2.0]) {
      path(
        Path()
          ..moveTo(x, 7)
          ..relativeQuadraticBezierTo(3, 5, 7, -.5),
        shadow,
        1.5,
      );
    }
    // Turn the head slightly toward the viewer.
    at(21, -6, 1, () {
      box(-10, 10, 20, 5, 2, coral);
      dot(2, 17, 3.7, sun);
      oval(-14, -8, 10, 5, face, -.4);
      oval(15, -8, 10, 5, face, .48);
      oval(1, -2, 14, 17, face);
      if (ram) {
        for (final side in [-1.0, 1.0]) {
          at(1 + side * 15, -12, 1, () {
            const horn = Color(0xffdd984c);
            dot(0, 0, 10, horn);
            dot(0, 1, 6, const Color(0xff885027));
            path(
              Path()
                ..moveTo(-8, 1)
                ..cubicTo(-8, 11, 6, 9, 5, 1)
                ..quadraticBezierTo(4, -4, 0, 0),
              sun,
              3.5,
            );
          }, flip: side < 0);
        }
      }
      for (final x in [-8.0, 0.0, 8.0]) {
        dot(x, -17 - x.abs() * .15, 7, wool);
      }
      dot(0, -22, 6, wool);
      for (final x in [-5.0, 7.0]) {
        dot(x, -3, 2.1, Colors.white);
        dot(x + .3, -3, 1, ink);
        oval(x * 1.35, 2, 2.4, 1.4, const Color(0xffce8682));
      }
      path(
        Path()
          ..moveTo(-2, 4)
          ..lineTo(1, 6)
          ..lineTo(4, 4),
        cream,
        1.5,
      );
      path(
        Path()
          ..moveTo(-3, 8)
          ..quadraticBezierTo(1, 11, 5, 8),
        cream,
        1.2,
      );
    });
  }

  void cloud(double x, double y, double s) => at(x, y, s, () {
    final color = Colors.white.withValues(alpha: dark ? .16 : .72);
    path(
      Path()
        ..moveTo(-35, 6)
        ..quadraticBezierTo(-35, -5, -20, -5)
        ..cubicTo(-15, -24, 9, -22, 13, -6)
        ..quadraticBezierTo(28, -12, 31, 6)
        ..close(),
      color,
    );
  });

  void lantern({Color glass = coral}) {
    const bronze = Color(0xffb57133);
    oval(0, -36, 5, 6, bronze);
    dot(0, -37, 3, sun);
    path(
      Path()
        ..moveTo(-19, -18)
        ..quadraticBezierTo(-18, -26, 0, -34)
        ..quadraticBezierTo(18, -26, 19, -18)
        ..close(),
      sun,
    );
    final body = Path()
      ..moveTo(-17, -17)
      ..lineTo(17, -17)
      ..lineTo(14, 20)
      ..lineTo(-14, 20)
      ..close();
    path(body, glass);
    path(body, bronze, 2.2);
    path(
      Path()
        ..moveTo(-9, 19)
        ..lineTo(-9, -4)
        ..quadraticBezierTo(-9, -11, 0, -15)
        ..quadraticBezierTo(9, -11, 9, -4)
        ..lineTo(9, 19)
        ..close(),
      cream,
    );
    star(0, 3, 8, const Color(0xffef9e39));
    box(-22, -20, 44, 5, 2, sun);
    box(-19, 18, 38, 6, 2, sun);
    box(-13, 24, 26, 4, 2, bronze);
    line(0, 28, 0, 34, bronze, 2);
    path(
      Path()
        ..moveTo(0, 31)
        ..lineTo(-5, 43)
        ..lineTo(5, 43)
        ..close(),
      sun,
    );
  }

  void mosque(Color dome, Color base) {
    for (final x in [-38.0, 38.0]) {
      box(x - 4, -16, 8, 50, 1, base);
      box(x - 6, -13, 12, 3, 1, sun);
      path(
        Path()
          ..moveTo(x - 5, -16)
          ..lineTo(x, -35)
          ..lineTo(x + 5, -16)
          ..close(),
        dome,
      );
      dot(x, -35, 1.7, sun);
      box(x - 1.5, -4, 3, 8, 1, sun);
    }
    box(-31, 8, 62, 26, 2, base);
    line(0, -21, 0, -36, sun, 2);
    at(0, -37, .15, () => crescent(0, 0, 29));
    path(
      Path()
        ..moveTo(-22, 8)
        ..cubicTo(-30, -12, -9, -13, 0, -28)
        ..cubicTo(9, -13, 30, -12, 22, 8)
        ..close(),
      dome,
    );
    path(
      Path()
        ..moveTo(-16, 7)
        ..quadraticBezierTo(-23, -5, -4, -19),
      Colors.white.withValues(alpha: .35),
      2,
    );
    box(-26, 6, 52, 3, 1, sun);
    for (final x in [-20.0, 0.0, 20.0]) {
      final r = x == 0 ? 7.0 : 4.0;
      path(
        Path()
          ..moveTo(x - r, 34)
          ..lineTo(x - r, 22)
          ..quadraticBezierTo(x - r, 17, x, 14)
          ..quadraticBezierTo(x + r, 17, x + r, 22)
          ..lineTo(x + r, 34)
          ..close(),
        cream,
      );
    }
  }

  void gift({Color paper = coral, Color ribbon = sun}) {
    box(-30, -10, 60, 46, 5, paper);
    box(-30, -10, 60, 12, 2, ink.withValues(alpha: .18));
    box(-34, -15, 68, 12, 3, paper);
    box(-5, -15, 10, 51, 1, ribbon);
    for (final side in [-1.0, 1.0]) {
      path(
        Path()
          ..moveTo(0, -15)
          ..cubicTo(15 * side, -48, 42 * side, -18, 0, -15),
        ribbon,
        5,
      );
    }
    star(-17, 13, 5, cream);
    star(17, 24, 4, cream);
  }

  void burst(Color color) {
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final dir = Offset.fromDirection(a);
      final end = i.isEven ? 32.0 : 23.0;
      line(13 * dir.dx, 13 * dir.dy, end * dir.dx, end * dir.dy, color, 3.4);
      dot((end + 8) * dir.dx, (end + 8) * dir.dy, 2.8, i.isEven ? coral : sun);
    }
    star(0, 0, 10, sun);
  }

  void bunting(double x, double y, double width, double depth, double flag) {
    final count = math.max(3, (width / flag).floor());
    Offset point(double t) =>
        Offset(x + width * t, y + depth * 4 * t * (1 - t));
    for (var i = 0; i < count; i++) {
      final a = point((i + .08) / count);
      final b = point((i + .92) / count);
      final mid = point((i + .5) / count);
      path(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(mid.dx, mid.dy + flag * .93)
          ..close(),
        [coral, sun, mint, cream][i % 4],
      );
    }
    path(
      Path()
        ..moveTo(x, y)
        ..relativeQuadraticBezierTo(width * .5, 2 * depth, width, 0),
      sun,
      1.3,
    );
  }

  void motif(int index) {
    switch (event) {
      case Celebration.isra:
      case Celebration.arafah:
      case Celebration.hijri:
      case Celebration.ashura:
      case Celebration.mawlid:
        occasionMotif(index % 3);
      case Celebration.adha:
        if (index % 3 == 0) {
          sheep(ram: true);
        } else if (index % 3 == 1) {
          sprig();
        } else {
          flower(petals: sun);
        }
      case Celebration.ramadan:
        if (index % 3 == 0) {
          lantern(glass: mint);
        } else if (index % 3 == 1) {
          crescent(0, 0, 38);
        } else {
          star(0, 0, 42, sun);
        }
      case Celebration.fitr:
        if (index % 3 == 0) {
          gift();
        } else if (index % 3 == 1) {
          burst(dark ? mint : coral);
        } else {
          star(0, 0, 42, coral);
        }
    }
  }

  void panorama(double w, double h) {
    final s = math.min(h / 116, w / 350);
    // Use a fixed-height horizon so longer translated headings can wrap.
    if (dark ||
        (event != Celebration.adha &&
            event != Celebration.arafah &&
            event != Celebration.ashura)) {
      for (var i = 0; i < w / 16; i++) {
        final x = (i * 157.8 + 12) % w;
        final y = (i * 59.2 + 7) % (h * .78);
        star(
          x,
          y,
          (i % 4 + 1) * 1.35,
          cream.withValues(alpha: x < w * .56 ? .27 : .85),
        );
      }
    }
    switch (event) {
      case Celebration.isra:
      case Celebration.arafah:
      case Celebration.hijri:
      case Celebration.ashura:
      case Celebration.mawlid:
        occasionBanner(w, h, s);
      case Celebration.adha:
        if (dark) {
          crescent(w - 134 * s, 33 * s, 18 * s);
        } else {
          dot(w - 124 * s, 36 * s, 23 * s, sun);
          cloud(w - 45 * s, 22 * s, .74 * s);
          cloud(w - 162 * s, 44 * s, .55 * s);
        }
        if (w > 580) {
          cloud(w * .58, 35 * s, .83 * s);
          cloud(w * .78, 49 * s, .61 * s);
          for (final x in [.64, .67, .7]) {
            final top = x == .67 ? 19.0 : 26.0;
            path(
              Path()
                ..moveTo(w * x, top)
                ..relativeQuadraticBezierTo(6, 0, 9, 5)
                ..relativeQuadraticBezierTo(3, -5, 9, -5),
              dark ? cream : ink,
              1.6,
            );
          }
        }
        final far = dark ? const Color(0xff1d575c) : const Color(0xff98bb57);
        path(
          Path()
            ..moveTo(0, h - 12 * s)
            ..cubicTo(w * .35, h - 50 * s, w * .45, h + 20 * s, w, h - 68 * s)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          far,
        );
        path(
          Path()
            ..moveTo(0, h - 21 * s)
            ..cubicTo(w * .22, h + 13 * s, w * .7, h - 62 * s, w, h - 31 * s)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          grass,
        );
        for (final x in [16.0, 30.0, 155.0]) {
          final y = h - (x == 155 ? 28 : 44) * s;
          line(w - x * s, y, w - x * s, y - 24 * s, ink, 2 * s);
          oval(w - x * s, y - 25 * s, 7 * s, (x == 30 ? 14 : 20) * s, leaf);
        }
        path(
          Path()
            ..moveTo(0, h - 6 * s)
            ..quadraticBezierTo(w * .47, h + 11 * s, w, h - 26 * s)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          leaf,
        );
        if (w > 680) {
          at(w * .59, h - 34 * s, .4 * s, () => sheep());
          at(w * .64, h - 36 * s, .44 * s, () => sheep(), flip: true);
        }
        oval(w - 70 * s, h - 19 * s, 46 * s, 5 * s, ink.withValues(alpha: .22));
        at(
          w - 72 * s,
          h - 59 * s,
          1.12 * s,
          () => sheep(ram: true),
          flip: true,
        );
        at(w - 123 * s, h - 39 * s, .66 * s, () => sheep());
        for (var i = 0; i < 12; i++) {
          at(
            w - ((i * 67) % 192 + 6) * s,
            h - (5 + i * 7 % 13) * s,
            (.06 + .024 * (i % 3)) * s,
            () => flower(petals: i.isEven ? sun : cream),
          );
        }
      case Celebration.ramadan:
        for (var i = 0; i < w / (74 * s); i++) {
          at(
            i * 74 * s,
            h - 2 * s,
            s * .78,
            () => mosque(const Color(0xff387082), const Color(0xff325476)),
          );
        }
        box(0, h - 12 * s, w, 12 * s, 0, const Color(0xff182957));
        at(
          w - 100 * s,
          h - 43 * s,
          s * 1.23,
          () => mosque(const Color(0xff48aeac), const Color(0xff182957)),
        );
        crescent(w - 151 * s, 31 * s, 19 * s);
        for (final x in [27.0, 58.0]) {
          final y = x == 27 ? 53.0 : 22.0;
          line(w - x * s, 0, w - x * s, y * s, sun, 1.5 * s);
          at(
            w - x * s,
            y * s,
            s * (x == 27 ? .94 : .58),
            () => lantern(glass: x == 27 ? coral : mint),
          );
        }
      case Celebration.fitr:
        bunting(0, -7 * s, w * .61, 14 * s, 12 * s);
        bunting(w * .61, -7 * s, w * .4, 19 * s, 15 * s);
        at(w - 122 * s, h - 63 * s, s * .87, () => burst(sun));
        at(w - 26 * s, h - 69 * s, s * .58, () => burst(cream));
        at(
          w - 76 * s,
          h - 51 * s,
          s * 1.24,
          () => gift(paper: mint, ribbon: cream),
        );
        at(w - 113 * s, h - 31 * s, s * .72, () => gift());
        at(
          w - 39 * s,
          h - 32 * s,
          s * .74,
          () => gift(paper: sun, ribbon: coral),
        );
        for (var i = 0; i < 14; i++) {
          final x = w - (i * 41 % 165 + 7) * s;
          final y = h - (i * 19 % 83 + 5) * s;
          line(x, y, x + 3 * s, y + 4 * s, i.isEven ? mint : coral, 2 * s);
        }
    }
  }

  void frame(double w, double h, double s) {
    switch (event) {
      case Celebration.isra:
      case Celebration.arafah:
      case Celebration.hijri:
      case Celebration.ashura:
      case Celebration.mawlid:
        occasionFrame(w, h, s);
      case Celebration.adha:
        path(
          Path()
            ..moveTo(0, h - 32 * s)
            ..quadraticBezierTo(w * .24, h, w * .5, h)
            ..quadraticBezierTo(w * .8, h, w, h - 28 * s)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          grass,
        );
        at(42 * s, h - 41 * s, .75 * s, () => sheep());
        at(w - 38 * s, h - 44 * s, .86 * s, () => sheep(ram: true), flip: true);
        at(13 * s, h - 13 * s, s * .34, sprig);
        at(w - 12 * s, h - 12 * s, s * .3, sprig);
        cloud(56 * s, 28 * s, s * .6);
        cloud(w - 55 * s, 24 * s, s * .5);
      case Celebration.ramadan:
        for (final x in [28 * s, w - 28 * s]) {
          line(x, 0, x, 43 * s, accent, 1.1);
          at(
            x,
            47 * s,
            .91 * s,
            () => lantern(glass: x < w / 2 ? mint : coral),
          );
          star(x + (x < w / 2 ? 29 : -29) * s, 38 * s, 6 * s, sun);
        }
        for (final x in [66 * s, w - 66 * s]) {
          at(
            x,
            h - 10 * s,
            s * .56,
            () => mosque(const Color(0xff3b8997), const Color(0xff344f81)),
          );
        }
      case Celebration.fitr:
        bunting(-4, -4, 76 * s, 14 * s, 12 * s);
        bunting(w - 72 * s, -4, 76 * s, 14 * s, 12 * s);
        at(49 * s, 45 * s, .52 * s, () => burst(coral));
        at(w - 52 * s, 42 * s, .54 * s, () => burst(dark ? mint : leaf));
        at(28 * s, h - 24 * s, .7 * s, gift);
        at(
          w - 30 * s,
          h - 26 * s,
          .78 * s,
          () => gift(paper: mint, ribbon: sun),
        );
    }
  }

  // A continuous horizon for the native widget backgrounds.
  void landscape(double w, double h) {
    final s = h / 50;
    switch (event) {
      case Celebration.isra:
      case Celebration.arafah:
      case Celebration.hijri:
      case Celebration.ashura:
      case Celebration.mawlid:
        occasionLandscape(w, h, s);
      case Celebration.adha:
        path(
          Path()
            ..moveTo(0, h * .82)
            ..cubicTo(w * .1, h * .36, w * .3, h * .98, w * .5, h * .72)
            ..quadraticBezierTo(w * .87, h * .32, w, h * .78)
            ..quadraticBezierTo(w * .58, h * 1.15, 0, h * .82)
            ..close(),
          grass,
        );
        at(w * .18, h * .48, .51 * s, () => sheep());
        at(w * .8, h * .45, .58 * s, () => sheep(ram: true), flip: true);
        at(w * .68, h * .61, .4 * s, () => sheep());
        for (var i = 0; i < 10; i++) {
          at(
            w * (.04 + i * .103),
            h * (.79 + i % 2 * .1),
            .08 * s,
            () => flower(petals: i.isEven ? sun : cream),
          );
        }
      case Celebration.ramadan:
        c.clipRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h),
            Radius.circular(h * .45),
          ),
        );
        for (var i = 0; i < 6; i++) {
          at(
            w * (.08 + i * .17),
            h * .87,
            s * .32,
            () => mosque(const Color(0xff3b8997), const Color(0xff344f81)),
          );
        }
        oval(w / 2, h * .88, w / 2, h * .11, const Color(0xff344f81));
        at(
          w * .49,
          h * .53,
          s * .65,
          () => mosque(const Color(0xff4fbdb1), const Color(0xff344f81)),
        );
        crescent(w * .72, h * .32, h * .23);
        for (final x in [.15, .85]) {
          line(x * w, 0, x * w, h * .3, sun, 1.1 * s);
          at(x * w, h * .44, .39 * s, lantern);
        }
      case Celebration.fitr:
        bunting(-5, h * .24, w * .52, h * .42, h * .32);
        bunting(w * .5, h * .24, w * .52, h * .42, h * .32);
        at(w * .5, h * .52, .6 * s, gift);
        at(w * .41, h * .7, .4 * s, () => gift(paper: mint));
        at(w * .59, h * .7, .4 * s, () => gift(paper: sun, ribbon: coral));
        for (final x in [.2, .8]) {
          at(w * x, h * .28, s * .3, () => burst(coral));
        }
    }
  }

  void wallpaper(double w, double h) {
    for (var row = 0; row * 100 < h + 60; row++) {
      for (var col = 0; col * 128 < w + 60; col++) {
        final x = col * 128.0 + (row.isEven ? 43 : 103);
        final y = row * 100.0 + 35;
        final index = (row + col) % 3;
        at(x, y, .52, () => motif(index), flip: row.isOdd);
        star(x + 49, y + 24, 6, accent);
        dot(x - 20, y + 43, 2.5, accent);
        dot(x + 35, y - 28, 1.9, accent);
      }
    }
  }

  void trim(double w, double h) {
    final tone = accent.withValues(alpha: .36);
    if (event == Celebration.fitr) {
      for (double x = 0; x < w; x += 92) {
        bunting(x, h - 12, 92, 4, 7);
      }
      return;
    }
    for (double x = 8; x < w; x += 26) {
      if (event == Celebration.mawlid) {
        at(x, h - 5, .11, rose);
        oval(x + 12, h - 4, 4, 1.6, leaf, -.55);
      } else if (event == Celebration.ashura) {
        path(
          Path()
            ..moveTo(x - 8, h - 5)
            ..relativeQuadraticBezierTo(6.5, -6, 13, 0)
            ..relativeQuadraticBezierTo(6.5, 6, 13, 0),
          tone,
          2,
        );
      } else if (event == Celebration.arafah) {
        path(
          Path()
            ..moveTo(x - 7, h - 2)
            ..lineTo(x, h - 9)
            ..lineTo(x + 7, h - 2),
          tone,
          2,
        );
        dot(x + 13, h - 5, 2, tone);
      } else if (event == Celebration.hijri) {
        crescent(x, h - 5, 4);
        star(x + 13, h - 5, 4, tone);
      } else if (event == Celebration.adha) {
        at(x, h - 5, .105, () => flower(petals: tone));
        oval(x + 12, h - 3, 4, 1.4, tone, -.6);
      } else {
        star(x, h - 5, 5, tone);
        dot(x + 13, h - 5, 1.5, tone);
      }
    }
  }
}

/// The same narrow illustrated trim follows app bars on secondary routes.
class FestivalAppBarBorder extends RoundedRectangleBorder {
  const FestivalAppBarBorder(this.event, this.dark);
  final Celebration event;
  final bool dark;
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.save();
    canvas.translate(rect.left, rect.top);
    FestivalArt(
      event,
      FestivalSurface.trim,
      dark: dark,
    ).paint(canvas, rect.size);
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is FestivalAppBarBorder &&
      event == other.event &&
      dark == other.dark;
  @override
  int get hashCode => Object.hash(event, dark);
}
