import 'package:flutter/foundation.dart';

import '../models/record.dart';
import '../services/storage.dart';

class RecordsController extends ChangeNotifier {
  RecordsController(this._storage);

  final RecordStorage _storage;
  List<LedgerRecord> _records = [];
  Future<void> _pending = Future<void>.value();
  bool _disposed = false;

  List<LedgerRecord> get records => List.unmodifiable(_records);
  Iterable<LedgerRecord> get recent => _records.reversed.take(3);

  Future<void> load() async {
    _records = await _storage.read();
    if (!_disposed) notifyListeners();
  }

  Future<void> save(LedgerRecord record) => _change((records) {
    final index = records.indexWhere((entry) => entry.id == record.id);
    if (index < 0) {
      records.add(record);
    } else {
      records[index] = record;
    }
  });

  Future<int> remove(LedgerRecord record) async {
    var index = -1;
    await _change((records) {
      index = records.indexWhere((entry) => entry.id == record.id);
      if (index >= 0) records.removeAt(index);
    });
    return index;
  }

  Future<void> restore(LedgerRecord record, int index) => _change((records) {
    if (index >= 0 && !records.any((entry) => entry.id == record.id)) {
      records.insert(index.clamp(0, records.length), record);
    }
  });

  Future<void> _change(void Function(List<LedgerRecord>) modify) {
    final operation = _pending.then((_) async {
      final next = List<LedgerRecord>.of(_records);
      modify(next);
      await _storage.write(next);
      _records = next;
      if (!_disposed) notifyListeners();
    });
    _pending = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
