import 'dart:math';
import '../constants/app_constants.dart';

class TicketCodeGenerator {
  TicketCodeGenerator._();

  static const String _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final Random _random = Random.secure();

  /// Generates a ticket code in the format 'VER-XXXXXX'
  static String generate() {
    final buffer = StringBuffer(AppConstants.ticketCodePrefix);
    for (int i = 0; i < 6; i++) {
      buffer.write(_chars[_random.nextInt(_chars.length)]);
    }
    return buffer.toString();
  }

  /// Validates a ticket code format
  static bool isValid(String code) {
    final regExp = RegExp(r'^VER-[A-Z0-9]{6}$');
    return regExp.hasMatch(code.trim().toUpperCase());
  }
}
