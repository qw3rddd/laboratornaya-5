import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class CalculationStore {
  CalculationStore(this.db, this.prefs);
  static Future<CalculationStore> open() async {
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
    final prefs = await SharedPreferences.getInstance();
    final db = await openDatabase(
      'interest_history.db',
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE calculations (id INTEGER PRIMARY KEY AUTOINCREMENT, capital REAL NOT NULL, years REAL NOT NULL, rate REAL NOT NULL, interest REAL NOT NULL, total REAL NOT NULL, created TEXT NOT NULL)',
      ),
    );
    return CalculationStore(db, prefs);
  }

  final Database db;
  final SharedPreferences prefs;
  Map<String, dynamic>? get draft {
    try {
      final s = prefs.getString('last_input');
      return s == null ? null : jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Map<String, Object?> row) async {
    await db.insert('calculations', row);
    if (!await prefs.setString('last_input', jsonEncode(row))) {
      throw StateError('preferences');
    }
  }

  Future<List<Map<String, Object?>>> read() =>
      db.query('calculations', orderBy: 'id DESC');
}
