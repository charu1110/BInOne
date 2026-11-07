import 'package:binone/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupees', () {
    test('uses Indian lakh/crore grouping', () {
      expect(formatRupees(10000000), '₹1,00,000');
      expect(formatRupees(1000000000), '₹1,00,00,000');
    });

    test('shows paise only when there are any', () {
      expect(formatRupees(123456789), '₹12,34,567.89');
      expect(formatRupees(150050), '₹1,500.50');
      expect(formatRupees(5), '₹0.05');
    });

    test('handles zero and negative amounts', () {
      expect(formatRupees(0), '₹0');
      expect(formatRupees(-50000), '-₹500');
    });
  });

  group('formatDate', () {
    test('formats as DD-MM-YYYY', () {
      expect(formatDate(DateTime.utc(2026, 1, 5, 6)), '05-01-2026');
    });

    test('uses the IST calendar date, not UTC', () {
      // 8:30 pm UTC on 31 March is 2:00 am IST on 1 April.
      expect(formatDate(DateTime.utc(2026, 3, 31, 20, 30)), '01-04-2026');
    });
  });
}
