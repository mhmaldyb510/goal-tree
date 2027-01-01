import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/datasources/mermaid_file_data_source.dart';
import '../cubits/import_cubit.dart';
import '../cubits/import_state.dart';
import '../widgets/import/import_review_view.dart';
import '../widgets/import/import_text_view.dart';

/// Brings a Mermaid chart in: first its text, then a check of what was read.
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  /// A box with more text than this becomes slow.
  static const _mostShown = 20000;

  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ImportCubit(context.read<MermaidFileDataSource>()),
      child: BlocConsumer<ImportCubit, ImportState>(
        listenWhen: (before, after) =>
            before is! ImportReviewing && after is ImportReviewing,
        // So that going back shows what was read, from a file too.
        listener: (_, state) {
          final text = (state as ImportReviewing).text;
          if (text.length <= _mostShown) _text.text = text;
        },
        builder: (context, state) => PopScope(
          canPop: state is! ImportReviewing,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<ImportCubit>().backToText();
          },
          child: switch (state) {
            ImportEditing(:final problem) => ImportTextView(
              controller: _text,
              problem: problem,
            ),
            ImportReviewing() => ImportReviewView(review: state),
          },
        ),
      ),
    );
  }
}
