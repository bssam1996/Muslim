import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'festival_art.dart';
import 'package:muslim/shared/app_theme.dart';

/// Bounds the web navigator and gives routes the size they actually occupy.
class ResponsiveWebViewport extends StatelessWidget {
  const ResponsiveWebViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.min(constraints.maxWidth, 1120.0);
      final mediaQuery = MediaQuery.of(context);
      final palette = AppPalette.of(context);
      return DecoratedBox(
        key: const ValueKey('web-backdrop'),
        decoration: BoxDecoration(gradient: palette.webBackdropGradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.95, -0.65),
                    radius: 0.9,
                    colors: [
                      (palette.dark ? const Color(0xFF7862C5) : Colors.white)
                          .withValues(alpha: palette.dark ? 0.24 : 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.95, 0.75),
                    radius: 0.85,
                    colors: [
                      const Color(
                        0xFF43AFA7,
                      ).withValues(alpha: palette.dark ? 0.24 : 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            if (palette.celebration case final event?)
              IgnorePointer(
                child: RepaintBoundary(
                  child: Opacity(
                    opacity: .42,
                    child: CustomPaint(
                      painter: FestivalArt(
                        event,
                        FestivalSurface.paper,
                        dark: palette.dark,
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.canvas,
                  boxShadow: [
                    if (constraints.maxWidth > width)
                      BoxShadow(
                        color: const Color(
                          0xFF1A173C,
                        ).withValues(alpha: palette.dark ? 0.55 : 0.18),
                        blurRadius: 48,
                        spreadRadius: 3,
                      ),
                  ],
                ),
                child: SizedBox(
                  width: width,
                  height: constraints.maxHeight,
                  child: MediaQuery(
                    data: mediaQuery.copyWith(
                      size: Size(width, mediaQuery.size.height),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class HomeDashboardLayout extends StatelessWidget {
  const HomeDashboardLayout({
    super.key,
    required this.prayerPanel,
    required this.contentPanel,
    required this.allowWideLayout,
    this.stretchPanels = true,
  });

  final Widget prayerPanel;
  final Widget contentPanel;
  final bool allowWideLayout;
  final bool stretchPanels;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (allowWideLayout && constraints.maxWidth >= 960) {
        // Content-sized pagers need loose heights so their measurements can
        // update the table. Fixed widths avoid intrinsic viewport queries.
        return Table(
          columnWidths: const {
            0: FixedColumnWidth(420),
            1: FixedColumnWidth(24),
            2: FlexColumnWidth(),
          },
          defaultVerticalAlignment: stretchPanels
              ? TableCellVerticalAlignment.intrinsicHeight
              : TableCellVerticalAlignment.top,
          children: [
            TableRow(
              children: [prayerPanel, const SizedBox.shrink(), contentPanel],
            ),
          ],
        );
      }
      return Column(children: [prayerPanel, contentPanel]);
    },
  );
}
