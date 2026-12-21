import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

// The supplied artwork is the single source for every launcher size.
final source = img.decodeJpg(
  File('assets/branding/focus360-logo.jpeg').readAsBytesSync(),
);
img.Image icon(int size) {
  final artwork = source!;
  final edge = min(artwork.width, artwork.height);
  final square = img.copyCrop(
    artwork,
    x: (artwork.width - edge) ~/ 2,
    y: (artwork.height - edge) ~/ 2,
    width: edge,
    height: edge,
  );
  return img.copyResize(
    square,
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );
}

void png(String path, int size) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(icon(size)));
}

void main() {
  png('android/app/src/main/res/drawable-nodpi/focus360_logo.png', 512);
  for (final entry in {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  }.entries) {
    png(
      'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      entry.value,
    );
  }
  for (final size in [192, 512]) {
    png('web/icons/Icon-$size.png', size);
    png('web/icons/Icon-maskable-$size.png', size);
  }
  png('web/favicon.png', 48);
  final contents = jsonDecode(
    File(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json',
    ).readAsStringSync(),
  );
  for (final entry in contents['images']) {
    final size =
        double.parse((entry['size'] as String).split('x')[0]) *
        double.parse((entry['scale'] as String).replaceAll('x', ''));
    png(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry['filename']}',
      size.round(),
    );
  }
  File(
    'windows/runner/resources/app_icon.ico',
  ).writeAsBytesSync(img.encodeIco(icon(256)));
}
