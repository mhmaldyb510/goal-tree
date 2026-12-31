import 'package:material_ui/material_ui.dart';

/// The words on a card. A long title shrinks to fit instead of being cut off.
class CardLabel extends StatelessWidget {
  const CardLabel({
    super.key,
    required this.title,
    required this.style,
    required this.isCentred,
    this.note,
  });

  final String title;
  final TextStyle style;
  final bool isCentred;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: isCentred
            ? Alignment.center
            : AlignmentDirectional.centerStart.resolve(
                Directionality.of(context),
              ),
        child: SizedBox(
          width: box.maxWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isCentred
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: isCentred ? TextAlign.center : TextAlign.start,
                style: style,
              ),
              ?note,
            ],
          ),
        ),
      ),
    );
  }
}
