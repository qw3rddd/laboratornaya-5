import 'package:flutter/material.dart';

import 'app.dart';
import 'data/calculation_store.dart';
import 'shared/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final store = await CalculationStore.open();
    runApp(CalculatorApp(store: store));
  } catch (_) {
    runApp(
      MaterialApp(
        theme: appTheme(),
        home: const Scaffold(
          body: Center(
            child: Text(
              'Не удалось открыть хранилище. Перезапустите приложение.',
            ),
          ),
        ),
      ),
    );
  }
}
