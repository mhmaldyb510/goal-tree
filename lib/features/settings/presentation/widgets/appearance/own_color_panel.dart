import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/color_math.dart';
import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/appearance_cubit.dart';
import 'gradient_slider.dart';

/// Hue, lightness and a color code for a color of one's own.
class OwnColorPanel extends StatefulWidget {
  const OwnColorPanel({super.key, required this.color});

  final int color;

  @override
  State<OwnColorPanel> createState() => _OwnColorPanelState();
}

class _OwnColorPanelState extends State<OwnColorPanel> {
  static const _darkest = 0.35;
  static const _lightest = 0.92;

  /// Kept apart from the color, which loses strength at the edges of what a
  /// screen can show.
  late var _mine = toOklch(widget.color);
  late final _code = TextEditingController(text: _hex(widget.color));
  late var _sent = widget.color;
  var _isBad = false;

  @override
  void didUpdateWidget(OwnColorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color == _sent) return;
    _sent = widget.color;
    _mine = toOklch(widget.color);
    _code.text = _hex(widget.color);
    _isBad = false;
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  static String _hex(int color) =>
      '#${color.toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color _solid(Oklch color) => Color(0xFF000000 | fromOklch(color));

  void _paint(int color) {
    _sent = color;
    context.read<AppearanceCubit>().paint(color);
  }

  void _slide({double? hue, double? lightness}) {
    setState(() {
      _mine = (
        l: (lightness ?? _mine.l).clamp(_darkest, _lightest),
        c: math.max(_mine.c, 0.15),
        h: hue ?? _mine.h,
      );
      _code.text = _hex(fromOklch(_mine));
      _isBad = false;
    });
    _paint(fromOklch(_mine));
  }

  void _type(String text) {
    final match = RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$')
        .firstMatch(text.trim());
    setState(() => _isBad = match == null);
    if (match == null) return;
    var digits = match[1]!;
    if (digits.length == 3) digits = digits.split('').map((d) => '$d$d').join();
    final color = int.parse(digits, radix: 16);
    setState(() => _mine = toOklch(color));
    _paint(color);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    // Text is moved lighter or darker when the color itself is hard to read.
    final shifted = palette.link != Color(0xFF000000 | widget.color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        GradientSlider(
          title: context.tr(LocaleKeys.hue),
          colors: [
            for (var hue = 0; hue <= 360; hue += 45)
              _solid((l: 0.72, c: 0.17, h: hue.toDouble())),
          ],
          value: _mine.h,
          min: 0,
          max: 360,
          onChanged: (hue) => _slide(hue: hue),
        ),
        GradientSlider(
          title: context.tr(LocaleKeys.lightness),
          colors: [
            for (final l in const [_darkest, 0.5, 0.65, 0.8, _lightest])
              _solid((l: l, c: _mine.c, h: _mine.h)),
          ],
          value: _mine.l,
          min: _darkest,
          max: _lightest,
          onChanged: (lightness) => _slide(lightness: lightness),
        ),
        FieldLabel(
          context.tr(LocaleKeys.color_code),
          child: TextField(
            controller: _code,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 9,
            onChanged: _type,
            decoration: InputDecoration(
              counterText: '',
              errorText: _isBad
                  ? context.tr(LocaleKeys.use_a_code_like_2563eb)
                  : null,
            ),
          ),
        ),
        if (shifted)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.tr(
                theme.brightness == Brightness.dark
                    ? LocaleKeys.links_use_a_lighter_shade_of_it_so_they
                    : LocaleKeys.links_use_a_darker_shade_of_it_so_they_s,
              ),
              style: theme.textTheme.bodyMedium!.copyWith(color: palette.muted),
            ),
          ),
      ],
    );
  }
}
