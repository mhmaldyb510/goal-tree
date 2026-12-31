import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/node_link.dart';

/// A link that opens in the browser.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.link});

  final NodeLink link;

  Future<void> _open() async {
    // Only web addresses, whatever an imported file may contain.
    final uri = Uri.tryParse(link.url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(onPressed: _open, child: Text(link.label)),
    );
  }
}
