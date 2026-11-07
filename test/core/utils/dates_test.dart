import 'package:binone/core/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ISO dates round-trip without shifting the day', () {
    final date = parseIsoDate('1980-08-15');
    expect(date, DateTime.utc(1980, 8, 15));
    expect(toIsoDate(date), '1980-08-15');
  });

  group('parseIndianDate', () {
    test('reads DD-MM-YYYY', () {
      expect(parseIndianDate('15-08-1980'), DateTime.utc(1980, 8, 15));
      expect(parseIndianDate(' 01-01-2000 '), DateTime.utc(2000));
    });

    test('rejects impossible or badly typed dates', () {
      expect(parseIndianDate('31-02-2020'), isNull);
      expect(parseIndianDate('15-13-1980'), isNull);
      expect(parseIndianDate('1980-08-15'), isNull);
      expect(parseIndianDate('15-08-80'), isNull);
      expect(parseIndianDate(''), isNull);
    });

    test('accepts 29 February only in leap years', () {
      expect(parseIndianDate('29-02-2024'), isNotNull);
      expect(parseIndianDate('29-02-2023'), isNull);
    });
  });

  test('todayInIndia uses the IST date', () {
    // 8:30 pm UTC on 31 March is already 1 April in India.
    expect(
      todayInIndia(DateTime.utc(2026, 3, 31, 20, 30)),
      DateTime.utc(2026, 4, 1),
    );
  });

  group('ageOn', () {
    final born = DateTime.utc(1980, 8, 15);

    test('counts the birthday itself as a completed year', () {
      expect(ageOn(born, DateTime.utc(2026, 8, 15)), 46);
    });

    test('is one less the day before the birthday', () {
      expect(ageOn(born, DateTime.utc(2026, 8, 14)), 45);
    });
  });
}
