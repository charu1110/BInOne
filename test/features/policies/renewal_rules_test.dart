import 'package:binone/features/policies/domain/claim.dart';
import 'package:binone/features/policies/domain/health_details.dart';
import 'package:binone/features/policies/domain/health_rules.dart';
import 'package:binone/features/policies/domain/motor_add_ons.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:binone/features/policies/domain/renewal_rules.dart';
import 'package:binone/features/policies/domain/revival_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

/// A car insured from 11 Dec 2025: own damage + owner-driver for a year,
/// third-party for three (new car).
Policy _car({List<String> addOns = const [], int ncb = 25}) => samplePolicy(
  id: 'car',
  type: PolicyType.motor,
  kindId: null,
  policyTermYears: null,
  policyNumber: 'OLD-2025',
  insurerName: 'HDFC Ergo',
  startDate: DateTime.utc(2025, 12, 11),
  paidUpTo: DateTime.utc(2025, 12, 11),
  motor: MotorDetails(
    registrationNumber: 'PB10XY4321',
    parts: {
      MotorPart.thirdParty: MotorPartCover(expiry: DateTime.utc(2028, 12, 10)),
      MotorPart.ownerDriverPa: MotorPartCover(
        premiumPaise: 37500,
        expiry: DateTime.utc(2026, 12, 10),
      ),
      MotorPart.ownDamage: MotorPartCover(expiry: DateTime.utc(2026, 12, 10)),
    },
    idvPaise: 112000000,
    ncbPercent: ncb,
    addOnIds: addOns,
  ),
);

Policy _floater() => samplePolicy(
  id: 'floater',
  type: PolicyType.health,
  kindId: 'familyFloater',
  policyTermYears: null,
  insurerName: 'Niva Bupa',
  startDate: DateTime.utc(2024, 4, 1),
  paidUpTo: DateTime.utc(2025, 4, 1),
  sumAssuredPaise: 50000000,
  health: const HealthDetails(
    bonusPaise: 10000000,
    preExistingWaitingMonths: 36,
  ),
);

RenewalInput _input(Policy policy, {String insurer = 'same'}) => RenewalInput(
  newStart: renewalStartDate(policy),
  policyNumber: 'NEW-2026',
  insurerId: insurer == 'same' ? policy.insurerId : 'star-health',
  insurerName: insurer == 'same' ? policy.insurerName : 'Star Health',
  premiumPaise: 2300000,
);

Claim _claim(DateTime date, {ClaimStatus status = ClaimStatus.settled}) =>
    Claim(policyId: 'car', clientId: 'c1', date: date, status: status);

void main() {
  test('health (yearly) and motor are renewed; the rest is marked paid', () {
    expect(usesRenewal(_car()), isTrue);
    expect(usesRenewal(_floater()), isTrue);
    expect(usesRenewal(samplePolicy()), isFalse);
    expect(
      usesRenewal(
        samplePolicy(
          type: PolicyType.health,
          kindId: 'individual',
          paymentMode: PaymentMode.monthly,
        ),
      ),
      isFalse,
    );
  });

  test('the next term starts the day after the earliest expiry', () {
    expect(renewalStartDate(_car()), DateTime.utc(2026, 12, 11));
    expect(renewalStartDate(_floater()), DateTime.utc(2026, 4, 1));
  });

  group('renewing a car', () {
    test('keeps last year in the history and starts the new term', () {
      final car = _car();
      final renewed = renewPolicy(car, _input(car));

      expect(renewed.policyNumber, 'NEW-2026');
      expect(renewed.premiumPaise, 2300000);
      expect(renewed.startDate, DateTime.utc(2026, 12, 11));
      final last = renewed.history.single;
      expect(last.policyNumber, 'OLD-2025');
      expect(last.startDate, DateTime.utc(2025, 12, 11));
      expect(last.endDate, DateTime.utc(2026, 12, 10));
      expect(last.ncbPercent, 25);
      expect(last.coverPaise, 112000000);
    });

    test('moves 1-year parts on and keeps the 3-year third-party', () {
      final parts = renewedParts(_car().motor!, DateTime.utc(2026, 12, 11));
      expect(parts[MotorPart.ownDamage]!.expiry, DateTime.utc(2027, 12, 10));
      expect(
        parts[MotorPart.ownerDriverPa]!.expiry,
        DateTime.utc(2027, 12, 10),
      );
      expect(parts[MotorPart.ownerDriverPa]!.premiumPaise, 37500);
      expect(parts[MotorPart.thirdParty]!.expiry, DateTime.utc(2028, 12, 10));
    });

    test('next due is the new expiry, and it is in force', () {
      final car = _car();
      final renewed = renewPolicy(
        car,
        RenewalInput(
          newStart: DateTime.utc(2026, 12, 11),
          policyNumber: 'NEW-2026',
          insurerId: car.insurerId,
          insurerName: car.insurerName,
          premiumPaise: 2300000,
          ncbPercent: renewedNcb(car.motor!, claimed: false),
        ),
      );
      expect(nextUnpaidDue(renewed), DateTime.utc(2027, 12, 10));
      expect(
        policyState(renewed, DateTime.utc(2027, 1, 5)).status,
        LiveStatus.inForce,
      );
      expect(renewed.motor!.ncbPercent, 35);
    });

    test('NCB goes up, or to 0 after a claim unless protected', () {
      expect(renewedNcb(_car().motor!, claimed: false), 35);
      expect(renewedNcb(_car().motor!, claimed: true), 0);
      expect(
        renewedNcb(_car(addOns: [ncbProtectorAddOnId]).motor!, claimed: true),
        25,
      );
    });

    test('a claim this term is found; rejected or older ones are not', () {
      final car = _car();
      expect(claimedThisTerm(car, [_claim(DateTime.utc(2026, 5, 2))]), isTrue);
      expect(
        claimedThisTerm(car, [
          _claim(DateTime.utc(2026, 5, 2), status: ClaimStatus.rejected),
        ]),
        isFalse,
      );
      expect(claimedThisTerm(car, [_claim(DateTime.utc(2025, 6, 1))]), isFalse);
    });
  });

  group('renewing health', () {
    test('waiting periods keep counting from the first policy', () {
      final floater = _floater();
      final before = waitingMilestones(floater);
      final renewed = renewPolicy(
        floater,
        RenewalInput(
          newStart: DateTime.utc(2026, 4, 1),
          policyNumber: floater.policyNumber,
          insurerId: floater.insurerId,
          insurerName: floater.insurerName,
          premiumPaise: 2400000,
          coverPaise: 100000000,
          bonusPaise: 20000000,
        ),
      );
      expect(renewed.health!.coveredSince, DateTime.utc(2024, 4, 1));
      expect(
        waitingMilestones(renewed).map((m) => m.date),
        before.map((m) => m.date),
      );
      expect(renewed.sumAssuredPaise, 100000000);
      expect(renewed.health!.bonusPaise, 20000000);
      expect(nextUnpaidDue(renewed), DateTime.utc(2027, 4, 1));
    });

    test('a new company means it was ported', () {
      final floater = _floater();
      final renewed = renewPolicy(floater, _input(floater, insurer: 'other'));
      expect(renewed.insurerName, 'Star Health');
      expect(renewed.health!.previousInsurer, 'Niva Bupa');
    });
  });

  group('revival of lapsed life policies', () {
    final today = DateTime.utc(2026, 11, 11);

    test('usually 5 years from the first unpaid premium', () {
      final lapsed = samplePolicy(
        startDate: DateTime.utc(2020, 3, 10),
        paidUpTo: DateTime.utc(2024, 3, 10),
      );
      expect(usualRevivalDeadline(lapsed, today), DateTime.utc(2030, 3, 10));
    });

    test('3 years for unit-linked plans', () {
      final ulip = samplePolicy(
        kindId: 'ulip',
        startDate: DateTime.utc(2020, 3, 10),
        paidUpTo: DateTime.utc(2024, 3, 10),
      );
      expect(usualRevivalDeadline(ulip, today), DateTime.utc(2028, 3, 10));
    });

    test('nothing to revive when in force, or for health/motor', () {
      expect(
        usualRevivalDeadline(
          samplePolicy(
            startDate: DateTime.utc(2020, 3, 10),
            paidUpTo: DateTime.utc(2026, 3, 10),
          ),
          today,
        ),
        isNull,
      );
      expect(usualRevivalDeadline(_car(), DateTime.utc(2027, 6, 1)), isNull);
    });
  });

  test('claims and history survive saving and loading', () {
    final claim = Claim(
      id: 'k1',
      policyId: 'car',
      clientId: 'c1',
      date: DateTime.utc(2026, 5, 2),
      status: ClaimStatus.approved,
      settlement: ClaimSettlement.cashless,
      claimFor: 'PB 10 XY 4321',
      place: 'City Motors',
      claimNumber: 'CL-77',
      claimedPaise: 4500000,
      settledPaise: 4000000,
      note: 'Rear bumper',
    );
    expect(Claim.fromMap('k1', claim.toMap()).toMap(), claim.toMap());

    final car = _car();
    final renewed = renewPolicy(car, _input(car));
    final loaded = Policy.fromMap('car', renewed.toMap());
    expect(loaded.toMap(), renewed.toMap());
    expect(loaded.history.single.policyNumber, 'OLD-2025');
  });
}
