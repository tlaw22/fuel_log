import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

void main() {
  test('launcher icons use the centered crop of the source artwork', () {
    final source =
        image.decodeImage(File('lib/img/app-icon.jpg').readAsBytesSync())!;
    final size = math.min(source.width, source.height);
    final crop = image.copyCrop(
      source,
      x: (source.width - size) ~/ 2,
      y: (source.height - size) ~/ 2,
      width: size,
      height: size,
    );
    expect(
      listEquals(File('lib/img/app-icon-launcher.png').readAsBytesSync(),
          image.encodePng(crop)),
      isTrue,
      reason: 'The prepared icon must match the source crop.',
    );

    final paths = <String, int>{
      'web/favicon.png': 16,
      'web/icons/Icon-192.png': 192,
      'web/icons/Icon-512.png': 512,
      'web/icons/Icon-maskable-192.png': 192,
      'web/icons/Icon-maskable-512.png': 512,
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png': 72,
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png': 96,
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png': 144,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
    };
    for (final entry in paths.entries) {
      final expected = image.copyResize(crop,
          width: entry.value,
          height: entry.value,
          interpolation: image.Interpolation.average);
      expect(
        listEquals(
            File(entry.key).readAsBytesSync(), image.encodePng(expected)),
        isTrue,
        reason: '${entry.key} must match the generated crop.',
      );
    }

    final windows = image.decodeIco(
        File('windows/runner/resources/app_icon.ico').readAsBytesSync())!;
    final expectedWindows = image.copyResize(crop,
        width: 256, height: 256, interpolation: image.Interpolation.average);
    expect((windows.width, windows.height), (256, 256));
    for (final (x, y) in [(0, 0), (64, 64), (128, 128), (192, 192)]) {
      final actual = windows.getPixel(x, y);
      final expected = expectedWindows.getPixel(x, y);
      expect(
          (actual.r, actual.g, actual.b), (expected.r, expected.g, expected.b));
    }
  });
}
