import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_formats.dart';

/// Sets progress in steps of 10, saving when the finger lifts.
class ProgressSlider extends StatefulWidget {
  const ProgressSlider({
    super.key,
    required this.percent,
    required this.onChanged,
  });

  final int percent;
  final ValueChanged<int> onChanged;

  @override
  State<ProgressSlider> createState() => _ProgressSliderState();
}

class _ProgressSliderState extends State<ProgressSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final value = _dragging ?? widget.percent.toDouble();

    return Slider(
      value: value,
      max: 100,
      divisions: 10,
      label: context.percent(value.round()),
      semanticFormatterCallback: (v) => context.percent(v.round()),
      onChanged: (v) => setState(() => _dragging = v),
      onChangeEnd: (v) {
        setState(() => _dragging = null);
        widget.onChanged(v.round());
      },
    );
  }
}
