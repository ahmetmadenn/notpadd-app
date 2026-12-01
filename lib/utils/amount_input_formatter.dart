import 'package:flutter/services.dart';

import 'format.dart';

class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;

    var input = newValue.text;
    final cursor = newValue.selection;
    final oldSelection = oldValue.selection;
    if (oldSelection.isValid &&
        oldValue.text.replaceRange(oldSelection.start, oldSelection.end, '.') ==
            input) {
      input = input.replaceRange(
        oldSelection.start,
        oldSelection.start + 1,
        ',',
      );
    } else if (RegExp(r'^[+-]?\d+\.\d{0,2}$').hasMatch(input)) {
      input = input.replaceFirst('.', ',');
    } else if (RegExp(r'^[+-]?\d{1,3}(,\d{3})+\.\d{1,2}$').hasMatch(input)) {
      input = input.replaceAll(',', '.');
      final decimal = input.lastIndexOf('.');
      input = input.replaceRange(decimal, decimal + 1, ',');
    }

    final raw = input.replaceAll('.', '');
    if (!RegExp(r'^[+-]?\d{0,12}(,\d{0,2})?$').hasMatch(raw)) {
      return oldValue;
    }
    final parts = raw.split(',');
    final whole = parts.first;
    final sign = whole.startsWith('-') || whole.startsWith('+') ? whole[0] : '';
    final digits = whole.substring(sign.length);
    final grouped = groupAmountDigits(
      digits.isEmpty && parts.length > 1 ? '0' : digits,
    );
    final result = '$sign$grouped${parts.length > 1 ? ',${parts.last}' : ''}';

    int mapOffset(int offset) {
      if (offset <= 0) return 0;
      if (offset >= input.length) return result.length;
      var characters = input.substring(0, offset).replaceAll('.', '').length;
      if (digits.isEmpty && parts.length > 1 && characters > sign.length) {
        characters++;
      }
      var index = 0;
      while (index < result.length && characters > 0) {
        if (result[index] != '.') characters--;
        index++;
      }
      return index;
    }

    return TextEditingValue(
      text: result,
      selection: cursor.isValid
          ? TextSelection(
              baseOffset: mapOffset(cursor.baseOffset),
              extentOffset: mapOffset(cursor.extentOffset),
            )
          : TextSelection.collapsed(offset: result.length),
    );
  }
}
