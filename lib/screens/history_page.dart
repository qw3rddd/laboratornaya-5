import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/history_cubit.dart';
import '../cubits/history_state.dart';
import '../shared/numbers.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('История расчётов')),
    body: BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.error!),
                TextButton(
                  onPressed: context.read<HistoryCubit>().load,
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }
        if (state.rows.isEmpty) {
          return const Center(child: Text('Пока нет сохранённых расчётов'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: state.rows.length,
          separatorBuilder: (_, index) => const Divider(),
          itemBuilder: (_, i) {
            final row = state.rows[i];
            return ListTile(
              title: Text('Итог: ${money((row['total'] as num).toDouble())} ₽'),
              subtitle: Text(
                'Капитал: ${row['capital']} ₽ · ${row['years']} лет · ${row['rate']} %\nДоход: ${row['interest']} ₽\n${row['created']}',
              ),
            );
          },
        );
      },
    ),
  );
}
