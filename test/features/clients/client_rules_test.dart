import 'package:binone/core/utils/contact_links.dart';
import 'package:binone/core/utils/formatters.dart';
import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/clients/domain/client_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  group('normalizeMobile', () {
    test('accepts the ways agents type Indian numbers', () {
      for (final input in [
        '9876543210',
        '98765 43210',
        '+91 98765-43210',
        '919876543210',
        '09876543210',
      ]) {
        expect(normalizeMobile(input), '+919876543210', reason: input);
      }
    });

    test('rejects numbers that are not Indian mobiles', () {
      expect(normalizeMobile('5876543210'), isNull); // starts with 5
      expect(normalizeMobile('987654321'), isNull); // 9 digits
      expect(normalizeMobile(''), isNull);
    });
  });

  test('normalizePan upper-cases and checks the shape', () {
    expect(normalizePan(' abcde1234f '), 'ABCDE1234F');
    expect(normalizePan('ABCD1234F'), isNull);
    expect(normalizePan('ABCDE12345'), isNull);
  });

  test('normalizeAadhaar keeps 12 digits not starting with 0 or 1', () {
    expect(normalizeAadhaar('2345 6789 0123'), '234567890123');
    expect(normalizeAadhaar('123456789012'), isNull);
    expect(normalizeAadhaar('23456789012'), isNull);
  });

  test('masks show only the last 4 characters', () {
    expect(maskPan('ABCDE1234F'), 'XXXXXX234F');
    expect(maskAadhaar('234567890123'), 'XXXX-XXXX-0123');
  });

  test('PIN code and email checks', () {
    expect(isValidPinCode('141001'), isTrue);
    expect(isValidPinCode('041001'), isFalse);
    expect(isValidPinCode('14100'), isFalse);
    expect(isValidEmail('test@example.com'), isTrue);
    expect(isValidEmail('test@example'), isFalse);
  });

  test('isValidDateOfBirth rejects future and over-120 dates', () {
    final today = DateTime.utc(2026, 11, 7);
    expect(isValidDateOfBirth(DateTime.utc(1980, 8, 15), today), isTrue);
    expect(isValidDateOfBirth(DateTime.utc(2026, 11, 8), today), isFalse);
    expect(isValidDateOfBirth(DateTime.utc(1900), today), isFalse);
  });

  group('searchClients', () {
    final clients = [
      sampleClient('1', 'Ravi Test', mobile: '+919811111111'),
      sampleClient('2', 'asha test', mobile: '+919822222222'),
      sampleClient('3', 'Mohan Sample', mobile: '+919833333333'),
    ];

    List<String> names(List<Client> result) => [for (final c in result) c.name];

    test('lists everyone A–Z, ignoring case', () {
      expect(names(searchClients(clients)), [
        'asha test',
        'Mohan Sample',
        'Ravi Test',
      ]);
    });

    test('matches part of a name', () {
      expect(names(searchClients(clients, query: 'TEST')), [
        'asha test',
        'Ravi Test',
      ]);
    });

    test('matches 3+ digits of a mobile, typed with spaces', () {
      expect(names(searchClients(clients, query: '98222 2')), ['asha test']);
      expect(searchClients(clients, query: '98'), isEmpty);
    });

    test('keeps only the given client ids (e.g. online customers)', () {
      expect(names(searchClients(clients, onlyIds: {'2'})), ['asha test']);
    });

    test('filters by client class, together with the search text', () {
      final ranked = [
        sampleClient('1', 'Ravi Test', clientClass: 'super'),
        sampleClient('2', 'Rani Test', clientClass: 'a'),
        sampleClient('3', 'Raju Sample', clientClass: 'super'),
      ];
      expect(names(searchClients(ranked, clientClass: 'super')), [
        'Raju Sample',
        'Ravi Test',
      ]);
      expect(
        names(searchClients(ranked, clientClass: 'super', query: 'test')),
        ['Ravi Test'],
      );
    });
  });

  test('formatMobile and contact links', () {
    expect(formatMobile('+919876543210'), '+91 98765 43210');
    expect(callUri('+919876543210').toString(), 'tel:+919876543210');
    expect(
      whatsAppUri('+919876543210').toString(),
      'https://wa.me/919876543210',
    );
  });

  group('Client map', () {
    test('round-trips through Firestore fields', () {
      final client = sampleClient(
        'x',
        'Ravi Test',
        familyHeadId: 'head',
        relation: FamilyRelation.son,
        pan: 'ABCDE1234F',
        aadhaar: '234567890123',
        clientClass: 'super',
        remarks: 'Prefers evening calls',
      );

      final copy = Client.fromMap('x', client.toMap());
      expect(copy.gender, Gender.male);
      expect(copy.remarks, 'Prefers evening calls');

      expect(copy.toMap(), client.toMap());
      expect(client.toMap()['dateOfBirth'], '1980-08-15');
    });

    test('leaves empty optional fields out', () {
      final map = sampleClient('x', 'Ravi Test').toMap();
      expect(map.keys, [
        'name',
        'mobile',
        'dateOfBirth',
        'consentAt',
        'gender',
      ]);
    });

    test('reads older clients saved without a gender', () {
      final map = sampleClient('x', 'Ravi Test').toMap()..remove('gender');
      expect(Client.fromMap('x', map).gender, isNull);
    });

    test('copyWith keeps the family link', () {
      final member = sampleClient(
        'x',
        'Ravi Test',
        familyHeadId: 'head',
        relation: FamilyRelation.son,
      );
      final copy = member.copyWith(id: 'y');
      expect(copy.familyHeadId, 'head');
      expect(copy.relation, FamilyRelation.son);
    });
  });
}
