// Run with flutter test tool/render_widget_art.dart when the artwork changes.
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/shared/celebration.dart';
import 'package:muslim/shared/festival_art.dart';

void main() {
  test('export shared festival artwork for Android RemoteViews', () async {
    final folder = Directory('android/app/src/main/res/drawable-xxhdpi')
      ..createSync(recursive: true);
    for (final event in Celebration.values) {
      for (final entry in const {
        FestivalSurface.marker: Size(36, 36),
        FestivalSurface.landscape: Size(320, 50),
        FestivalSurface.paper: Size(384, 200),
      }.entries) {
        final size = entry.value;
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)..scale(3);
        if (entry.key == FestivalSurface.paper) {
          canvas.saveLayer(
            Offset.zero & size,
            Paint()..color = const Color(0x23ffffff),
          );
        }
        FestivalArt(event, entry.key, dark: false).paint(canvas, size);
        if (entry.key == FestivalSurface.paper) canvas.restore();
        final picture = recorder.endRecording();
        final image = await picture.toImage(
          (size.width * 3).round(),
          (size.height * 3).round(),
        );
        final data = await image.toByteData(format: ImageByteFormat.png);
        File(
          '${folder.path}/festival_${event.name}_${entry.key.name}.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
        image.dispose();
        picture.dispose();
      }
    }
  });
}
