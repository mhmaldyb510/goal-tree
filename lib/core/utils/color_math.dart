import 'dart:math' as math;

/// sRGB colour maths ported from the design. Colours are 24-bit RGB integers.
typedef Oklch = ({double l, double c, double h});

double _linear(int channel) {
  final v = channel / 255;
  return v <= 0.04045
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

List<double> _linearRgb(int rgb) => [
  _linear(rgb >> 16 & 0xFF),
  _linear(rgb >> 8 & 0xFF),
  _linear(rgb & 0xFF),
];

double _luminance(int rgb) {
  final [r, g, b] = _linearRgb(rgb);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// WCAG contrast ratio between two colours, from 1 to 21.
double contrastRatio(int a, int b) {
  final x = _luminance(a), y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

double _cbrt(double v) => v <= 0 ? 0 : math.pow(v, 1 / 3).toDouble();

Oklch toOklch(int rgb) {
  final [r, g, b] = _linearRgb(rgb);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  final a = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
  final bb = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
  return (
    l: 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    c: math.sqrt(a * a + bb * bb),
    h: (math.atan2(bb, a) * 180 / math.pi + 360) % 360,
  );
}

int _channel(double v) {
  final q = v.clamp(0.0, 1.0);
  final gamma = q <= 0.0031308
      ? 12.92 * q
      : 1.055 * math.pow(q, 1 / 2.4) - 0.055;
  return (255 * gamma).round();
}

/// Gives up strength, not lightness, when a colour is outside what a screen can
/// show.
int fromOklch(Oklch colour) {
  final radians = colour.h * math.pi / 180;
  for (var k = colour.c; ; k = math.max(0, k - 0.004)) {
    final a = k * math.cos(radians), b = k * math.sin(radians);
    final x = math.pow(colour.l + 0.3963377774 * a + 0.2158037573 * b, 3);
    final y = math.pow(colour.l - 0.1055613458 * a - 0.0638541728 * b, 3);
    final z = math.pow(colour.l - 0.0894841775 * a - 1.291485548 * b, 3);
    final rgb = [
      4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z,
      -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z,
      -0.0041960863 * x - 0.7034186147 * y + 1.707614701 * z,
    ];
    if (k <= 0 || rgb.every((v) => v > -0.0005 && v < 1.0005)) {
      return _channel(rgb[0]) << 16 | _channel(rgb[1]) << 8 | _channel(rgb[2]);
    }
  }
}

/// Moves a colour lighter or darker until it reads on every ground given.
int readable(int rgb, List<int> grounds, double min, double step) {
  final start = toOklch(rgb);
  var l = start.l;
  var out = rgb;
  for (
    var i = 0;
    i < 220 && grounds.any((g) => contrastRatio(out, g) < min);
    i++
  ) {
    l = (l + step).clamp(0.0, 1.0);
    out = fromOklch((l: l, c: start.c, h: start.h));
  }
  return out;
}
