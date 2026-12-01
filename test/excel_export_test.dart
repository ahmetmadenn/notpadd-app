import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notpadd_app/models/record.dart';
import 'package:notpadd_app/services/excel_export.dart';

void main() {
  test('workbook totals keep record types and currencies separate', () async {
    await initializeDateFormatting('tr_TR');
    LedgerRecord record(
      String id,
      Currency currency,
      RecordType type,
      int cents,
    ) => LedgerRecord(
      id: id,
      date: DateTime(2026, 11, 29),
      name: id,
      amountInCents: cents,
      currency: currency,
      type: type,
      description: '',
    );

    final workbook = Excel.decodeBytes(
      ExcelExport().encode([
        record('1', Currency.eur, RecordType.received, 750),
        record('2', Currency.eur, RecordType.received, 250),
        record('3', Currency.eur, RecordType.given, 420),
        record('4', Currency.usd, RecordType.given, 900),
      ]),
    );
    final totals = workbook['Toplamlar'].rows;
    expect(workbook['Kayıtlar'].maxRows, 5);
    expect(totals, hasLength(3));
    expect(totals[1][1]!.value, IntCellValue(10));
    expect(totals[1][2]!.value, DoubleCellValue(4.2));
    expect(totals[2][1]!.value, IntCellValue(0));
    expect(totals[2][2]!.value, IntCellValue(9));
  });
}
