import 'package:material_ui/material_ui.dart';

/// A full screen with a fixed header, and room for actions underneath.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.header,
    required this.body,
    this.bottomBar,
  });

  final Widget header;
  final Widget body;

  /// Messages appear above it.
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: bottomBar == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}
