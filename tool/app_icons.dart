// Draws the launcher icons and iOS launch images from the logo the app shows.
// Run again when the logo or its colours change:
//   flutter test tool/app_icons.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/utils/app_colors.dart';
import 'package:goal_tree/core/widgets/brand_mark_painter.dart';

const _icons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const _launch = 'ios/Runner/Assets.xcassets/LaunchImage.imageset';

/// How much of its tile the logo fills, as in the design.
const _markShare = 0.75;

void main() {
  test('writes the app icons', () async {
    // Android before 8.0 has no adaptive icons: a rounded tile with a margin.
    const densities = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final MapEntry(key: density, value: size) in densities.entries) {
      await _draw(
        'android/app/src/main/res/mipmap-$density/ic_launcher.png',
        size,
        margin: size / 24,
        rounded: true,
      );
    }

    // iOS rounds the corners itself, and refuses transparency.
    final contents = jsonDecode(
      File('$_icons/Contents.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final image in contents['images'] as List<dynamic>) {
      final {
        'size': String size,
        'scale': String scale,
        'filename': String name,
      } = image as Map<String, dynamic>;
      final points = double.parse(size.split('x').first);
      final pixels = (points * int.parse(scale.replaceAll('x', ''))).round();
      await _draw('$_icons/$name', pixels, opaque: true);
    }

    for (final (suffix, scale) in [('', 1), ('@2x', 2), ('@3x', 3)]) {
      await _draw(
        '$_launch/LaunchImage$suffix.png',
        144 * scale,
        background: false,
      );
    }
  });
}

Future<void> _draw(
  String path,
  int size, {
  double margin = 0,
  bool rounded = false,
  bool background = true,
  bool opaque = false,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final tile = size - margin * 2;
  canvas.translate(margin, margin);
  if (background) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & Size.square(tile),
        Radius.circular(rounded ? tile / 4 : 0),
      ),
      Paint()..color = const Color(0xFF000000 | AppColors.brand),
    );
  }
  // Without a tile the logo fills the image.
  final mark = background ? tile * _markShare : tile;
  canvas.translate((tile - mark) / 2, (tile - mark) / 2);
  const BrandMarkPainter(Color(0xFF000000 | AppColors.navy))
      .paint(canvas, Size.square(mark));

  final image = await recorder.endRecording().toImage(size, size);
  final pixels = await image.toByteData(
    format: ImageByteFormat.rawStraightRgba,
  );
  File(
    path,
  ).writeAsBytesSync(_png(size, pixels!.buffer.asUint8List(), alpha: !opaque));
}

/// A square PNG. Flutter's own encoder always adds an alpha channel.
List<int> _png(int size, Uint8List rgba, {required bool alpha}) {
  final rows = BytesBuilder();
  for (var y = 0; y < size; y++) {
    rows.addByte(0);
    for (var x = 0; x < size; x++) {
      final start = (y * size + x) * 4;
      rows.add(Uint8List.sublistView(rgba, start, start + (alpha ? 4 : 3)));
    }
  }
  final header = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, alpha ? 6 : 2);

  return [
    ...[137, 80, 78, 71, 13, 10, 26, 10],
    ..._chunk('IHDR', header.buffer.asUint8List()),
    ..._chunk('IDAT', zlib.encode(rows.takeBytes())),
    ..._chunk('IEND', const []),
  ];
}

List<int> _chunk(String type, List<int> data) {
  final body = [...ascii.encode(type), ...data];
  var crc = 0xFFFFFFFF;
  for (final byte in body) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? 0xEDB88320 ^ (crc >> 1) : crc >> 1;
    }
  }
  List<int> word(int value) =>
      (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

  return [...word(data.length), ...body, ...word(crc ^ 0xFFFFFFFF)];
}
