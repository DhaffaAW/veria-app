import 'package:flutter_test/flutter_test.dart';
import 'package:veria/core/utils/ticket_code_generator.dart';
import 'package:veria/core/utils/currency_formatter.dart';

void main() {
  group('TicketCodeGenerator Tests', () {
    test('Generates code with VER- prefix and 10 total characters', () {
      final code = TicketCodeGenerator.generate();
      expect(code.startsWith('VER-'), isTrue);
      expect(code.length, equals(10));
    });

    test('Validates formatted codes correctly', () {
      expect(TicketCodeGenerator.isValid('VER-A8B3K1'), isTrue);
      expect(TicketCodeGenerator.isValid('INVALID'), isFalse);
    });
  });

  group('CurrencyFormatter Tests', () {
    test('Formats IDR correctly', () {
      final formatted = CurrencyFormatter.formatRupiah(250000);
      expect(formatted.contains('250.000'), isTrue);
    });
  });
}
