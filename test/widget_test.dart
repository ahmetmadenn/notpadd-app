import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notpadd_app/main.dart';
import 'package:notpadd_app/models/record.dart';
import 'package:notpadd_app/services/storage.dart';

class MemoryRecordStorage extends RecordStorage {
  List<LedgerRecord> records = [];

  @override
  Future<List<LedgerRecord>> read() async => records;

  @override
  Future<void> write(List<LedgerRecord> records) async {
    this.records = records;
  }
}

void main() {
  testWidgets('record can be added and appears in recent entries', (
    tester,
  ) async {
    await initializeDateFormatting('tr_TR');
    await tester.runAsync(NotpaddApp.preloadFonts);
    final storage = MemoryRecordStorage();
    await tester.pumpWidget(NotpaddApp(storage: storage));
    await tester.pumpAndSettle();
    expect(find.text('Henüz kayıt yok'), findsOneWidget);

    await tester.tap(find.text('Yeni Kayıt Ekle'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ada Yılmaz');
    await tester.enterText(fields.at(1), '1250.50');
    expect(find.text('1.250,50'), findsOneWidget);
    await tester.ensureVisible(find.text('Verilen'));
    await tester.tap(find.text('Verilen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt başarılı bir şekilde işlendi'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ana Sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('Ada Yılmaz'), findsOneWidget);
    expect(find.text('1 kayıt'), findsOneWidget);
    expect(find.text('Gelen'), findsOneWidget);
    expect(find.text('Giden'), findsOneWidget);
    expect(find.text('1.250,50 ₺'), findsNWidgets(2));
    expect(storage.records.single.amountInCents, 125050);
    expect(storage.records.single.type, RecordType.given);

    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(find.text('Alınan kayıt yok'), findsOneWidget);
    expect(find.text('Ada Yılmaz'), findsNothing);
    await tester.tap(find.text('Verilen'));
    await tester.pumpAndSettle();
    expect(find.text('Ada Yılmaz'), findsOneWidget);
  });
}
