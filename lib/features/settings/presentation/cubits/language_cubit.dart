import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/language_data_source.dart';

/// The picked language code, or null to follow the phone.
class LanguageCubit extends Cubit<String?> {
  LanguageCubit(this._source) : super(_source.code);

  final LanguageDataSource _source;

  Future<void> choose(String? code) async {
    emit(code);
    await _source.save(code);
  }
}
