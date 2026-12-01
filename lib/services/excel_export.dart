import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/record.dart';
import '../utils/format.dart';

class ExcelExport {
  List<int> encode(List<LedgerRecord> records) {
    final workbook = Excel.createExcel();
    workbook.rename(workbook.getDefaultSheet()!, 'Kayıtlar');
    final sheet = workbook['Kayıtlar'];
    const headings = [
      'Tarih',
      'Ad Soyad',
      'Miktar',
      'Para Tipi',
      'Kayıt Tipi',
      'Açıklama',
    ];
    const widths = [15.0, 30.0, 18.0, 14.0, 15.0, 52.0];
    _writeHeader(sheet, headings, widths);
    for (final record in records) {
      sheet.appendRow([
        TextCellValue(formatDate(record.date)),
        TextCellValue(record.name),
        DoubleCellValue(record.amountInCents / 100),
        TextCellValue(record.currency.label),
        TextCellValue(record.type.label),
        TextCellValue(record.description),
      ]);
    }
    final totals = <(Currency, RecordType), int>{};
    for (final record in records) {
      final key = (record.currency, record.type);
      totals[key] = (totals[key] ?? 0) + record.amountInCents;
    }
    final summary = workbook['Toplamlar'];
    _writeHeader(summary, ['Para Tipi', 'Alınan', 'Verilen'], [15, 20, 20]);
    final currencies = totals.keys.map((key) => key.$1).toSet();
    for (final currency in Currency.values.where(currencies.contains)) {
      summary.appendRow([
        TextCellValue(currency.label),
        DoubleCellValue((totals[(currency, RecordType.received)] ?? 0) / 100),
        DoubleCellValue((totals[(currency, RecordType.given)] ?? 0) / 100),
      ]);
    }
    final bytes = workbook.encode();
    if (bytes == null) throw StateError('XLSX oluşturulamadı.');
    return bytes;
  }

  Future<void> share(List<LedgerRecord> records) async {
    final bytes = encode(records);
    final cache = await getTemporaryDirectory();
    final folder = await cache.createTemp('notpadd_');
    final name =
        'notpadd_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
    final file = await File('${folder.path}/$name').writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
      ),
    );
  }

  void _writeHeader(Sheet sheet, List<String> headings, List<double> widths) {
    final headingStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#1F4D3A'),
      fontColorHex: ExcelColor.white,
    );
    for (var column = 0; column < headings.length; column++) {
      sheet.setColumnWidth(column, widths[column]);
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: column, rowIndex: 0),
      );
      cell.value = TextCellValue(headings[column]);
      cell.cellStyle = headingStyle;
    }
  }
}
