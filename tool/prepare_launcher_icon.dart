// Prepares the square launcher image from the original application artwork.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as image;

Future<void> main() async {
  final source = File('lib/img/app-icon.jpg');
  final decoded = image.decodeImage(await source.readAsBytes());
  if (decoded == null) {
    throw FormatException('Could not decode ${source.path}.');
  }
  final size = math.min(decoded.width, decoded.height);
  final cropped = image.copyCrop(
    decoded,
    x: (decoded.width - size) ~/ 2,
    y: (decoded.height - size) ~/ 2,
    width: size,
    height: size,
  );
  await File('lib/img/app-icon-launcher.png')
      .writeAsBytes(image.encodePng(cropped));
}
