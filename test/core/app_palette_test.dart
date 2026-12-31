import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/theme/app_palette.dart';
import 'package:goal_tree/core/utils/app_colors.dart';
import 'package:goal_tree/core/utils/color_math.dart';

Map<String, Color> _tokens(AppPalette p) => {
  'bg': p.bg,
  'surface': p.surface,
  'sheet': p.sheet,
  'border': p.border,
  'line': p.line,
  'ink': p.ink,
  'muted': p.muted,
  'err': p.err,
  'onErr': p.onErr,
  'ok': p.ok,
  'info': p.info,
  'fill': p.fill,
  'onFill': p.onFill,
  'press': p.press,
  'link': p.link,
  'rim': p.rim,
  'dot': p.dot,
  'navy': p.navy,
  'scrim': p.scrim,
  'root': p.root,
  'onRoot': p.onRoot,
  'rootNote': p.rootNote,
  'rootLine': p.rootLine,
  'warn': p.warn,
  'warnEdge': p.warnEdge,
  'toast': p.toast,
};

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

int _rgb(Color c) => c.toARGB32() & 0xFFFFFF;

void main() {
  // Values computed by the design's own colour code.
  final fixture = jsonDecode(
    File('test/fixtures/design_palette.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('every seed and mode gives the same colours as the design', () {
    for (final MapEntry(key: seed, value: modes) in fixture.entries) {
      for (final mode in PaletteMode.values) {
        final palette = AppPalette.fromSeed(
          int.parse(seed.substring(1), radix: 16),
          mode,
        );
        expect(
          _tokens(palette).map((k, v) => MapEntry(k, _hex(v))),
          (modes as Map<String, dynamic>)[mode.name],
          reason: '$seed ${mode.name}',
        );
      }
    }
  });

  test('button and link text reach 4.5:1 for every swatch and mode', () {
    for (final seed in AppColors.swatches) {
      for (final mode in PaletteMode.values) {
        final p = AppPalette.fromSeed(seed, mode);
        final reason = '${seed.toRadixString(16)} ${mode.name}';

        expect(
          contrastRatio(_rgb(p.onFill), _rgb(p.fill)),
          greaterThanOrEqualTo(4.5),
          reason: 'button label, $reason',
        );
        for (final ground in [p.bg, p.surface, p.sheet]) {
          expect(
            contrastRatio(_rgb(p.link), _rgb(ground)),
            greaterThanOrEqualTo(4.5),
            reason: 'link, $reason',
          );
        }
      }
    }
  });
}
