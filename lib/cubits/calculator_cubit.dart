import 'package:flutter_bloc/flutter_bloc.dart';

import '../shared/numbers.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalcState> {
  CalculatorCubit({this.save}) : super(const CalcState());
  final Future<void> Function(Map<String, Object?>)? save;
  Future<void> calculate(
    String capital,
    String years,
    String rate,
    bool consent,
  ) async {
    if (state.busy) return;
    final p = number(capital), t = number(years), r = number(rate);
    if (p == null || t == null || r == null || p <= 0 || t <= 0 || r < 0) {
      emit(
        const CalcState(
          error: 'Введите положительные капитал и срок, ставку не ниже нуля.',
        ),
      );
      return;
    }
    if (!consent) {
      emit(const CalcState(error: 'Подтвердите согласие на обработку данных.'));
      return;
    }
    // Все расчёты выполняются в Cubit, без перехода на другой экран.
    final interest = p * (r / 100) * t, total = p + p * (r / 100) * t;
    if (!interest.isFinite || !total.isFinite) {
      emit(const CalcState(error: 'Слишком большие значения.'));
      return;
    }
    final result = {
      'capital': p,
      'years': t,
      'rate': r,
      'interest': interest,
      'total': total,
      'created': DateTime.now().toIso8601String(),
    };
    emit(const CalcState(busy: true));
    try {
      await save?.call(result);
      if (!isClosed) emit(CalcState(result: result));
    } catch (_) {
      if (!isClosed) {
        emit(
          const CalcState(
            error: 'Не удалось сохранить расчёт. Проверьте доступ к хранилищу.',
          ),
        );
      }
    }
  }

  void edit() => emit(const CalcState());
}
