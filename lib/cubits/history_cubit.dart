import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/calculation_store.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this.store) : super(const HistoryState());
  final CalculationStore store;
  Future<void> load() async {
    emit(const HistoryState(loading: true));
    try {
      final rows = await store.read();
      if (!isClosed) emit(HistoryState(rows: rows));
    } catch (_) {
      if (!isClosed) {
        emit(const HistoryState(error: 'Не удалось загрузить историю.'));
      }
    }
  }
}
