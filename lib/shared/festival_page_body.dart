import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'festival_art.dart';

/// Keep the illustration behind the page and out of its hit testing. The
/// scrollable stays mounted when a celebration starts or ends at midnight.
class FestivalPageBody extends StatelessWidget {
  const FestivalPageBody({
    super.key,
    required this.child,
    this.safeArea = true,
    this.home = false,
  });

  final Widget child;
  final bool safeArea;
  final bool home;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (palette.celebration case final event?)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: home ? (palette.dark ? .115 : .14) : .075,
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
          ),
        safeArea ? SafeArea(child: child) : child,
      ],
    );
  }
}
