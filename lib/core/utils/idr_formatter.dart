import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class IdrFormatter {
  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('id_ID');

  /// Formats integer rupiah amount without decimal places, e.g. `Rp 50.000` or `Rp 0`.
  static String format(int amount, {bool showPlusSign = false}) {
    final absFormatted = _numberFormat.format(amount.abs()).replaceAll(',', '.');
    if (amount < 0) {
      return '-Rp $absFormatted';
    }
    if (showPlusSign && amount > 0) {
      return '+Rp $absFormatted';
    }
    return 'Rp $absFormatted';
  }

  /// Formats plain thousands with dot separator (no `Rp ` prefix), e.g. `50.000`.
  static String formatNumberOnly(int amount) {
    return _numberFormat.format(amount.abs()).replaceAll(',', '.');
  }

  /// Parses formatted digits like `50.000` or `Rp 50.000` to integer `50000`.
  static int parseDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }
}

class IdrCurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final parsed = int.tryParse(digits) ?? 0;
    final formatted = IdrFormatter.formatNumberOnly(parsed);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
