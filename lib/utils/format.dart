import 'package:intl/intl.dart';

import '../models/record.dart';

String formatDate(DateTime value) =>
    DateFormat('dd.MM.yyyy', 'tr_TR').format(value);

final _money = NumberFormat.decimalPatternDigits(
  locale: 'tr_TR',
  decimalDigits: 2,
);
String formatMoney(int cents, Currency currency) =>
    '${_money.format(cents / 100)} ${currency.symbol}';

int? parseAmount(String input) {
  var value = input.trim();
  final negative = value.startsWith('-');
  if (negative || value.startsWith('+')) {
    value = value.substring(1);
  }
  final comma = value.lastIndexOf(',');
  final dot = value.lastIndexOf('.');
  if (comma >= 0 && dot >= 0) {
    final decimal = comma > dot ? ',' : '.';
    final grouping = decimal == ',' ? '.' : ',';
    final escaped = RegExp.escape(grouping);
    if (!RegExp('^\\d{1,3}($escaped\\d{3})+${RegExp.escape(decimal)}\\d{0,2}\$')
        .hasMatch(value)) {
      return null;
    }
    value = value.replaceAll(grouping, '');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(value)) {
    value = value.replaceAll('.', '');
  }
  final match = RegExp(r'^(\d+)(?:[,.](\d{0,2}))?$').firstMatch(value);
  if (match == null) return null;
  final whole = int.tryParse(match[1]!);
  if (whole == null || whole > 999999999999) return null;
  final fraction = int.parse((match[2] ?? '').padRight(2, '0'));
  final cents = whole * 100 + fraction;
  return negative ? -cents : cents;
}

String groupAmountDigits(String digits) =>
    digits.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.');

String editableAmount(int cents) {
  final absolute = cents.abs();
  final sign = cents < 0 ? '-' : '';
  return '$sign${groupAmountDigits((absolute ~/ 100).toString())},${(absolute % 100).toString().padLeft(2, '0')}';
}
