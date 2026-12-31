import 'package:material_ui/material_ui.dart';

/// One action of the tree panel. Long words shrink rather than wrap.
class PanelButton extends StatelessWidget {
  const PanelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isMain = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, maxLines: 1),
    );
    const padding = EdgeInsets.symmetric(horizontal: 10);

    return isMain
        ? FilledButton(
            style: FilledButton.styleFrom(padding: padding),
            onPressed: onPressed,
            child: text,
          )
        : OutlinedButton(
            style: OutlinedButton.styleFrom(padding: padding),
            onPressed: onPressed,
            child: text,
          );
  }
}
