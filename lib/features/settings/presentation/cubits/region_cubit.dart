import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/region_format.dart';
import '../../data/datasources/region_data_source.dart';

class RegionCubit extends Cubit<RegionFormat> {
  RegionCubit(this._source)
    : super(
        RegionFormat(
          clock: ClockChoice.values.asNameMap()[_source.readClock()],
          dateOrder:
              DateOrder.values.asNameMap()[_source.readDateOrder()] ??
              DateOrder.monthFirst,
          digits:
              DigitStyle.values.asNameMap()[_source.readDigits()] ??
              DigitStyle.western,
        ),
      );

  final RegionDataSource _source;

  void chooseClock(ClockChoice clock) {
    emit(state.copyWith(clock: clock));
    _source.saveClock(clock.name);
  }

  void chooseDateOrder(DateOrder order) {
    emit(state.copyWith(dateOrder: order));
    _source.saveDateOrder(order.name);
  }

  void chooseDigits(DigitStyle digits) {
    emit(state.copyWith(digits: digits));
    _source.saveDigits(digits.name);
  }
}
