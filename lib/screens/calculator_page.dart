import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/calculator_cubit.dart';
import '../cubits/calculator_state.dart';
import '../shared/numbers.dart';
import '../shared/student.dart';
import '../cubits/history_cubit.dart';
import '../data/calculation_store.dart';
import 'history_page.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, this.store});
  final CalculationStore? store;
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final form = GlobalKey<FormState>();
  final p = TextEditingController(),
      t = TextEditingController(),
      r = TextEditingController();
  bool consent = false;
  @override
  void initState() {
    super.initState();
    final draft = widget.store?.draft;
    if (draft != null) {
      p.text = '${draft['capital']}';
      t.text = '${draft['years']}';
      r.text = '${draft['rate']}';
    }
  }

  @override
  void dispose() {
    p.dispose();
    t.dispose();
    r.dispose();
    super.dispose();
  }

  Widget field(
    String label,
    TextEditingController control, {
    bool zero = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: TextFormField(
      controller: control,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      validator: (value) {
        final n = number(value ?? '');
        return n == null || (zero ? n < 0 : n <= 0)
            ? 'Введите ${zero ? 'неотрицательное' : 'положительное'} число'
            : null;
      },
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 80,
      title: const Text(studentName, maxLines: 2),
      leading: widget.store == null
          ? null
          : IconButton(
              tooltip: 'История расчётов',
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => HistoryCubit(widget.store!)..load(),
                    child: const HistoryPage(),
                  ),
                ),
              ),
            ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: BlocBuilder<CalculatorCubit, CalcState>(
              builder: (context, state) {
                final result = state.result;
                if (result != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Результат расчёта',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${money(result['total'] as double)} ₽',
                        style: const TextStyle(
                          fontSize: 36,
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Доход: ${money(result['interest'] as double)} ₽'),
                      const SizedBox(height: 12),
                      Text(
                        'Капитал: ${result['capital']} ₽\nСрок: ${result['years']} лет\nСтавка: ${result['rate']} %',
                        style: const TextStyle(height: 1.8),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'I = P × r × t / 100\nS = P + I',
                        style: TextStyle(fontSize: 20, height: 1.6),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: context.read<CalculatorCubit>().edit,
                        child: const Text('Изменить данные'),
                      ),
                    ],
                  );
                }
                return Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.store == null
                            ? 'Лабораторная 4 · Вариант 3'
                            : 'Лабораторная 5 · Вариант 3',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Простые проценты',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ставка — годовая. Срок — в годах. Расчёт без капитализации.',
                      ),
                      const SizedBox(height: 28),
                      field('Исходный капитал, ₽', p),
                      field('Срок, лет', t),
                      field('Годовая ставка, %', r, zero: true),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: consent,
                        onChanged: state.busy
                            ? null
                            : (v) => setState(() => consent = v ?? false),
                        title: const Text('Согласен на обработку данных'),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            state.error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: state.busy
                            ? null
                            : () {
                                if (form.currentState!.validate()) {
                                  context.read<CalculatorCubit>().calculate(
                                    p.text,
                                    t.text,
                                    r.text,
                                    consent,
                                  );
                                }
                              },
                        child: Text(state.busy ? 'Сохранение…' : 'Рассчитать'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
