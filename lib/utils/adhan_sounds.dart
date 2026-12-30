import 'dart:math';

import 'package:flutter/services.dart';

import '../shared/constants.dart';

const randomAdhan = 'random';

List<String> bundledAdhans(AssetManifest manifest) =>
    manifest
        .listAssets()
        .where(
          (path) =>
              path.startsWith('assets/adhan/') &&
              path.toLowerCase().endsWith('.mp3'),
        )
        .map(adhanSoundKeyFromAssetPath)
        .toSet()
        .toList()
      ..sort();

String chooseAdhan(List<String> recordings, {Random? random}) {
  if (recordings.isEmpty) throw StateError('No bundled Adhan recordings');
  return recordings[(random ?? Random()).nextInt(recordings.length)];
}
