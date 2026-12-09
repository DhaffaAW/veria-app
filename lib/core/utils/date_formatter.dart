import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (!_isInitialized) {
      try {
        await initializeDateFormatting('id_ID', null);
        _isInitialized = true;
      } catch (_) {
        // Fallback gracefully if initialization fails
      }
    }
  }

  static const List<String> _monthNamesShort = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  static const List<String> _monthNamesLong = [
    '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  static const List<String> _dayNames = [
    '', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  /// Format: 'Sabtu, 15 November 2026'
  static String formatEventDate(DateTime dt) {
    try {
      return DateFormat('EEEE, d MMMM y', 'id_ID').format(dt);
    } catch (_) {
      final day = _dayNames[dt.weekday];
      final month = _monthNamesLong[dt.month];
      return '$day, ${dt.day} $month ${dt.year}';
    }
  }

  /// Format: '15 Nov 2026, 19:32'
  static String formatDateTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    try {
      return DateFormat('d MMM y, HH:mm', 'id_ID').format(dt);
    } catch (_) {
      final month = _monthNamesShort[dt.month];
      return '${dt.day} $month ${dt.year}, $hh:$mm';
    }
  }

  /// Format short date: '15 Nov 2026'
  static String formatShortDate(DateTime dt) {
    try {
      return DateFormat('d MMM y', 'id_ID').format(dt);
    } catch (_) {
      final month = _monthNamesShort[dt.month];
      return '${dt.day} $month ${dt.year}';
    }
  }
}
