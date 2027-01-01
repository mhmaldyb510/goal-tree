import 'package:flutter/widgets.dart';

import '../utils/region_format.dart';

/// Hands the chosen formats down, so what shows a date redraws when they change.
class RegionScope extends InheritedWidget {
  const RegionScope({super.key, required this.format, required super.child});

  final RegionFormat format;

  static RegionFormat of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RegionScope>()?.format ??
      const RegionFormat();

  @override
  bool updateShouldNotify(RegionScope oldWidget) => format != oldWidget.format;
}
