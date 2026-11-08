import 'package:binone/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseRupeesToPaise reads whole and decimal amounts exactly', () {
    expect(parseRupeesToPaise('25000'), 2500000);
    expect(parseRupeesToPaise('4,962.7'), 496270);
    expect(parseRupeesToPaise('₹ 1,200.50'), 120050);
    expect(parseRupeesToPaise('0.05'), 5);
  });

  test('parseRupeesToPaise rejects anything else', () {
    expect(parseRupeesToPaise(''), isNull);
    expect(parseRupeesToPaise('12.345'), isNull);
    expect(parseRupeesToPaise('-50'), isNull);
    expect(parseRupeesToPaise('abc'), isNull);
  });

  test('paiseToInput turns paise back into typed form', () {
    expect(paiseToInput(2500000), '25000');
    expect(paiseToInput(496270), '4962.70');
    expect(parseRupeesToPaise(paiseToInput(496270)), 496270);
  });
}
