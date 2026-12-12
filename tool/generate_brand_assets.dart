import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

double segment(double x, double y, double ax, double ay, double bx, double by) {
  final t =
      (((x - ax) * (bx - ax) + (y - ay) * (by - ay)) /
              ((bx - ax) * (bx - ax) + (by - ay) * (by - ay)))
          .clamp(0, 1);
  return sqrt(pow(x - ax - t * (bx - ax), 2) + pow(y - ay - t * (by - ay), 2));
}

img.Image icon(int size) {
  final image = img.Image(width: size, height: size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final dx = x / size, dy = y / size;
      final radius = sqrt(pow(dx - .5, 2) + pow(dy - .5, 2));
      final ring = (radius - .30).abs() < .027;
      final check =
          min(
            segment(dx, dy, .36, .50, .46, .60),
            segment(dx, dy, .46, .60, .65, .38),
          ) <
          .025;
      image.setPixelRgba(
        x,
        y,
        ring || check ? 93 : 14,
        ring || check ? 219 : 19,
        ring || check ? 174 : 24,
        255,
      );
    }
  }
  return image;
}

void png(String path, int size) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(icon(size)));
}

void main() {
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
