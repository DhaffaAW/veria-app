import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Formats amount into Indonesian Rupiah format: 'Rp 250.000'
  static String formatRupiah(int amount) {
    return _formatter.format(amount).trim();
  }
}
