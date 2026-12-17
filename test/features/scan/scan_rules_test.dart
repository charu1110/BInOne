import 'dart:io';

import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/policies/domain/health_rules.dart';
import 'package:binone/features/policies/domain/motor_add_ons.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/plan_kinds.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/scan/scan_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scan_samples.dart';

Client _client(String id, String name, {String? mobile, DateTime? dob}) =>
    Client(
      id: id,
      name: name,
      mobile: mobile ?? '+919800000000',
      dateOfBirth: dob ?? DateTime.utc(1980, 4, 15),
      consentAt: DateTime.utc(2026),
    );

final _today = DateTime.utc(2026, 11, 11);

void main() {
  final ravi = _client('ravi', 'Ravi Test', mobile: '+919812345678');

  group('summary', () {
    test('reads the proposer, tidying an all-capitals name', () {
      final summary = summarizeScan(lifeScan());
      expect(summary.kind, ScanDocumentKind.policySchedule);
      expect(summary.insurerName, 'LIC');
      expect(summary.policyNumber, '987650001');
      expect(summary.proposer.name, 'Shri Ravi Test');
      expect(summary.proposer.mobile, '+919812345678');
      expect(summary.proposer.dateOfBirth, DateTime.utc(1980, 4, 15));
      expect(summary.proposer.gender, Gender.male);
      expect(summary.proposer.pinCode, '141001');
      expect(summary.warnings, ['Page 2 was slightly blurred.']);
      expect(summary.isEmpty, isFalse);
    });

    test('a non-insurance document is empty', () {
      expect(summarizeScan(emptyScan()).isEmpty, isTrue);
    });

    test('unexpected values are treated as not found', () {
      final fields = emptyScan()
        ..['documentKind'] = 'policySchedule'
        ..['policyNumber'] = 42
        ..['proposer'] = 'nonsense';
      final summary = summarizeScan(fields);
      expect(summary.policyNumber, isNull);
      expect(summary.proposer.name, isNull);
      expect(summary.isEmpty, isTrue);
    });
  });

  group('finding the client', () {
    final asha = _client('asha', 'Asha Test');
    final otherRavi = _client(
      'ravi2',
      'Ravi Test',
      dob: DateTime.utc(1990, 1, 1),
    );

    test('matches by name ignoring titles, and by mobile', () {
      final proposer = summarizeScan(lifeScan()).proposer;
      expect(likelyClients(proposer, [asha, ravi]), [ravi]);
    });

    test('a same-named client with another birth date is not suggested', () {
      final proposer = summarizeScan(lifeScan()).proposer;
      expect(likelyClients(proposer, [otherRavi]), isEmpty);
    });
  });

  group('life draft', () {
    late ScanDraft draft;
    setUp(() {
      draft = buildScanDraft(
        lifeScan(),
        clientId: 'ravi',
        clients: [ravi],
        today: _today,
      );
    });

    test('fills the core fields', () {
      final p = draft.policy;
      expect(draft.gaps, isEmpty);
      expect(p.clientId, 'ravi');
      expect(p.insurerId, 'lic');
      expect(p.policyNumber, '987650001');
      expect(p.planUin, '512N999V01');
      expect(p.type, PolicyType.life);
      expect(p.kindId, 'savings');
      expect(p.startDate, DateTime.utc(2024, 3, 28));
      expect(p.premiumPaise, 2548050);
      expect(p.sumAssuredPaise, 50000000);
      expect(p.paymentMode, PaymentMode.yearly);
      expect(p.payType, PremiumPayType.limited);
      expect(p.policyTermYears, 21);
      expect(p.premiumPayingTermYears, 15);
      expect(p.maturityType, MaturityType.guaranteed);
      expect(p.maturityGuaranteedPaise, 95000000);
      expect(draft.filledCount, greaterThan(20));
    });

    test('the son is a typed insured person', () {
      final insured = draft.policy.insured!;
      expect(insured.clientId, isNull);
      expect(insured.name, 'Aman Test');
      expect(insured.relation, FamilyRelation.son);
    });

    test('nominee shares are split equally to 100 when not printed', () {
      final nominees = draft.policy.nominees;
      expect(nominees.map((n) => n.sharePercent), [34, 33, 33]);
      expect(nominees.first.name, 'Asha Test');
      expect(nominees.first.relation, FamilyRelation.mother);
      expect(draft.notes.single.kind, ScanNoteKind.sharesSplitEqually);
    });

    test('rider rows without a name are dropped', () {
      expect(draft.policy.riders.single.name, 'Accident benefit');
      expect(draft.policy.riders.single.premiumPaise, 50000);
    });

    test('missing required fields become gaps, not guesses', () {
      final fields = lifeScan()
        ..['insurerName'] = ''
        ..['policyNumber'] = ''
        ..['startDate'] = '2024-02-30'
        ..['premium'] = 'about 25k';
      final gappy = buildScanDraft(
        fields,
        clientId: 'ravi',
        clients: [ravi],
        today: _today,
      );
      expect(gappy.gaps, ScanGap.values.toSet());
    });

    test('an insured person without a birth date is left out with a note', () {
      final fields = lifeScan()
        ..['lifeAssured'] = {
          'name': 'Aman Test',
          'dateOfBirth': '',
          'relationToProposer': 'son',
        };
      final result = buildScanDraft(
        fields,
        clientId: 'ravi',
        clients: [ravi],
        today: _today,
      );
      expect(result.policy.insured, isNull);
      expect(
        result.notes.map((n) => n.kind),
        contains(ScanNoteKind.insuredSkipped),
      );
    });

    test('an insured person who is a client is linked', () {
      final aman = _client('aman', 'Aman Test');
      final result = buildScanDraft(
        lifeScan(),
        clientId: 'ravi',
        clients: [ravi, aman],
        today: _today,
      );
      expect(result.policy.insured!.clientId, 'aman');
    });
  });

  test('health draft: members, period, bonus and usual waiting periods', () {
    final draft = buildScanDraft(
      healthScan(),
      clientId: 'ravi',
      clients: [ravi],
      today: _today,
    );
    final p = draft.policy;
    expect(p.insurerId, 'niva-bupa');
    expect(p.type, PolicyType.health);
    expect(p.kindId, 'familyFloater');
    final health = p.health!;
    expect(health.members, hasLength(2));
    expect(health.members[0].person.clientId, 'ravi');
    expect(health.members[0].cardId, 'M-1');
    expect(health.members[1].person.name, 'Sunita Test');
    expect(health.members[1].person.relation, FamilyRelation.spouse);
    expect(health.periodYears, 2);
    expect(health.bonusPaise, 20000000);
    expect(health.coveredSince, DateTime.utc(2019, 1, 10));
    expect(health.tpaHelpline, '1800-000-0000');
    expect(health.preExistingWaitingMonths, usualPreExistingWaitingMonths);
    expect(draft.notes.single.kind, ScanNoteKind.memberSkipped);
    expect(draft.notes.single.name, 'Kid Test');
    expect(p.motor, isNull);
  });

  test('motor draft: plate, parts, NCB and known add-ons only', () {
    final draft = buildScanDraft(
      motorScan(),
      clientId: 'ravi',
      clients: [ravi],
      today: _today,
    );
    final motor = draft.policy.motor!;
    expect(draft.policy.insurerId, 'hdfc-ergo');
    expect(motor.registrationNumber, 'PB10AB1234');
    expect(motor.vehicleType, VehicleType.car);
    expect(motor.manufactureYear, 2021);
    expect(motor.fuel, FuelType.petrol);
    expect(motor.idvPaise, 45000000);
    expect(motor.ncbPercent, 25);
    expect(motor.parts.keys, {MotorPart.ownDamage, MotorPart.thirdParty});
    expect(motor.parts[MotorPart.ownDamage]!.premiumPaise, 900000);
    expect(
      motor.parts[MotorPart.thirdParty]!.expiry,
      DateTime.utc(2026, 5, 31),
    );
    expect(motor.addOnIds, ['zeroDep', 'roadside']);
    expect(motor.financier, 'Sample Bank');
    expect(draft.policy.health, isNull);
  });

  test('a motor scan without part details starts with the usual parts', () {
    final fields = motorScan();
    (fields['motor'] as Map<String, dynamic>)
      ..['ownDamageExpiry'] = ''
      ..['ownDamagePremium'] = ''
      ..['thirdPartyExpiry'] = ''
      ..['thirdPartyPremium'] = '';
    final draft = buildScanDraft(
      fields,
      clientId: 'ravi',
      clients: [ravi],
      today: _today,
    );
    expect(draft.policy.motor!.parts.keys, {
      MotorPart.thirdParty,
      MotorPart.ownerDriverPa,
      MotorPart.ownDamage,
    });
  });

  test('tidyName keeps mixed-case names as printed', () {
    expect(tidyName('  RAVI   KUMAR '), 'Ravi Kumar');
    expect(tidyName('Ravi McKay'), 'Ravi McKay');
  });

  // The server's schema lists the app's ids; this fails if one side changes
  // without the other.
  test('the scan server knows every plan kind, add-on and relation', () {
    final schema = File('scan-server/src/schema.ts').readAsStringSync();
    for (final id in [
      for (final kind in planKinds) kind.id,
      for (final addOn in motorAddOns) addOn.id,
      for (final relation in FamilyRelation.values) relation.name,
    ]) {
      expect(schema, contains('"$id"'), reason: '$id missing from schema.ts');
    }
  });
}
