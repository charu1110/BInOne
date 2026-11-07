import 'package:binone/features/codes/domain/agency_code.dart';
import 'package:binone/features/codes/domain/code_rules.dart';
import 'package:flutter_test/flutter_test.dart';

AgencyCode _code(String id, String company, String number) => AgencyCode(
  id: id,
  insurerId: company.toLowerCase(),
  insurerName: company,
  type: CodeType.agent,
  codeNumber: number,
);

void main() {
  test('normalizeCodeNumber ignores spaces and case', () {
    expect(normalizeCodeNumber(' abc 12 3x '), 'ABC123X');
  });

  test('cleanOptional turns blank text into null', () {
    expect(cleanOptional('   '), isNull);
    expect(cleanOptional(null), isNull);
    expect(cleanOptional('  Wife '), 'Wife');
  });

  group('isDuplicateCode', () {
    final existing = [_code('1', 'LIC', '0123456X')];

    test('same company and number, typed differently', () {
      expect(
        isDuplicateCode(
          existing: existing,
          insurerName: 'lic',
          codeNumber: '0123 456x',
        ),
        isTrue,
      );
    });

    test('same number with a different company is allowed', () {
      expect(
        isDuplicateCode(
          existing: existing,
          insurerName: 'HDFC Life',
          codeNumber: '0123456X',
        ),
        isFalse,
      );
    });

    test('the code being edited is not its own duplicate', () {
      expect(
        isDuplicateCode(
          existing: existing,
          insurerName: 'LIC',
          codeNumber: '0123456X',
          editingId: '1',
        ),
        isFalse,
      );
    });
  });

  test('groupCodesByCompany sorts companies and codes', () {
    final groups = groupCodesByCompany([
      _code('1', 'LIC', 'B2'),
      _code('2', 'HDFC Life', 'Z9'),
      _code('3', 'LIC', 'A1'),
    ]);

    expect(groups.keys, ['HDFC Life', 'LIC']);
    expect(groups['LIC']!.map((c) => c.codeNumber), ['A1', 'B2']);
  });

  group('AgencyCode map', () {
    test('round-trips through Firestore fields', () {
      const code = AgencyCode(
        id: 'x',
        insurerId: 'lic',
        insurerName: 'LIC',
        type: CodeType.partner,
        codeNumber: 'P1',
        holder: CodeHolder.family,
        holderName: 'Sunita',
        holderRelation: 'Wife',
        note: 'Old code',
      );

      final copy = AgencyCode.fromMap('x', code.toMap());

      expect(copy.toMap(), code.toMap());
      expect(copy.holderName, 'Sunita');
    });

    test('drops family details for the agent\'s own code', () {
      const code = AgencyCode(
        insurerId: 'lic',
        insurerName: 'LIC',
        type: CodeType.agent,
        codeNumber: 'A1',
        holderName: 'Leftover name',
      );

      expect(code.toMap().containsKey('holderName'), isFalse);
      expect(code.toMap().containsKey('note'), isFalse);
    });
  });
}
