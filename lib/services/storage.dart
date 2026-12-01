import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/record.dart';

class RecordStorage {
  late final _preferences = SharedPreferencesAsync();
  static const _key = 'notpadd.records.v1';

  Future<List<LedgerRecord>> read() async {
    final value = await _preferences.getString(_key);
    if (value == null) return [];
    final entries = jsonDecode(value) as List<dynamic>;
    return entries
        .map((entry) => LedgerRecord.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> write(List<LedgerRecord> records) =>
      _preferences.setString(_key, jsonEncode(records));
}
