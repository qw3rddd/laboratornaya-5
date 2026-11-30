import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/calculator_cubit.dart';
import 'screens/calculator_page.dart';
import 'shared/theme.dart';
import 'data/calculation_store.dart';

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key, required this.store});

  final CalculationStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: BlocProvider(
      create: (_) => CalculatorCubit(save: store.save),
      child: CalculatorPage(store: store),
    ),
  );
}
