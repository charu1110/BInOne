import 'package:binone/features/policies/domain/motor_add_ons.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/motor_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

Policy _motor(MotorDetails motor, {DateTime? startDate}) => samplePolicy(
  type: PolicyType.motor,
  kindId: null,
  policyTermYears: null,
  startDate: startDate ?? DateTime.utc(2025, 12, 11),
  motor: motor,
);

void main() {
  group('registration numbers', () {
    test('are tidied to upper case without spaces', () {
      expect(normalizeRegistration('pb 10-ab 1234'), 'PB10AB1234');
      expect(normalizeRegistration(' 22 bh 1234 aa '), '22BH1234AA');
    });

    test('accept state, older and Bharat-series plates', () {
      for (final plate in [
        'PB10AB1234',
        'MH01AA1111',
        'DL3CAB1234', // Delhi: 1-digit RTO + letter series
        'KA05M1234',
        'GJ011234', // older plate without series letters
        '22BH1234AA',
        '21BH0001A',
      ]) {
        expect(isValidRegistration(plate), isTrue, reason: plate);
      }
    });

    test('refuse numbers that cannot be plates', () {
      for (final plate in ['1234', 'PBAB1234', 'PB10AB12345', '22BH12AA']) {
        expect(isValidRegistration(plate), isFalse, reason: plate);
      }
    });

    test('are shown with spaces', () {
      expect(formatRegistration('PB10AB1234'), 'PB 10 AB 1234');
      expect(formatRegistration('22BH1234AA'), '22 BH 1234 AA');
      expect(formatRegistration('GJ011234'), 'GJ 01 1234');
    });
  });

  group('no-claim bonus', () {
    test('steps up 0 → 20 → 25 → 35 → 45 → 50 and stays at 50', () {
      expect([0, 20, 25, 35, 45, 50].map((ncb) => nextNcb(ncb)), [
        20,
        25,
        35,
        45,
        50,
        50,
      ]);
    });

    test('a claim resets it unless protected', () {
      expect(nextNcb(35, claimed: true), 0);
      expect(nextNcb(35, claimed: true, protected: true), 35);
    });

    test('can be kept for 90 days after expiry', () {
      expect(ncbLastDay(DateTime.utc(2026, 12, 10)), DateTime.utc(2027, 3, 10));
    });

    test('the NCB protector add-on is recognised', () {
      expect(
        hasNcbProtector(const MotorDetails(addOnIds: [ncbProtectorAddOnId])),
        isTrue,
      );
      expect(hasNcbProtector(const MotorDetails()), isFalse);
    });
  });

  test('a part running N years ends the day before', () {
    final start = DateTime.utc(2025, 12, 11);
    expect(expiryAfterYears(start, 1), DateTime.utc(2026, 12, 10));
    expect(expiryAfterYears(start, 3), DateTime.utc(2028, 12, 10));
  });

  group('renewal dates', () {
    final motor = MotorDetails(
      parts: {
        // New car: 3-year third-party, 1-year own damage.
        MotorPart.thirdParty: MotorPartCover(
          expiry: DateTime.utc(2028, 12, 10),
        ),
        MotorPart.ownerDriverPa: MotorPartCover(
          expiry: DateTime.utc(2026, 12, 10),
        ),
        MotorPart.ownDamage: MotorPartCover(expiry: DateTime.utc(2026, 12, 10)),
      },
    );

    test('the first renewal is the earliest expiry', () {
      expect(firstMotorRenewal(motor), DateTime.utc(2026, 12, 10));
      expect(firstMotorRenewal(const MotorDetails()), isNull);
    });

    test('dues follow the earliest expiry, then every year', () {
      final policy = _motor(motor)
          .copyWith(paidUpTo: DateTime.utc(2025, 12, 11));
      expect(nextUnpaidDue(policy), DateTime.utc(2026, 12, 10));
      expect(dueDateAt(policy, 2), DateTime.utc(2027, 12, 10));
    });

    test('without expiries it renews a year after the start', () {
      final policy = _motor(const MotorDetails())
          .copyWith(paidUpTo: DateTime.utc(2025, 12, 11));
      expect(nextUnpaidDue(policy), DateTime.utc(2026, 12, 11));
    });

    test('no grace: expired the day after expiry', () {
      final policy = _motor(motor)
          .copyWith(paidUpTo: DateTime.utc(2025, 12, 11));
      expect(
        policyState(policy, DateTime.utc(2026, 12, 10)).status,
        LiveStatus.inForce,
      );
      expect(
        policyState(policy, DateTime.utc(2026, 12, 11)).status,
        LiveStatus.expired,
      );
    });
  });

  test('owner-driver cover is missing unless taken or exempt', () {
    expect(isMissingOwnerPa(const MotorDetails()), isTrue);
    expect(isMissingOwnerPa(const MotorDetails(ownerPaExempt: true)), isFalse);
    expect(
      isMissingOwnerPa(
        const MotorDetails(parts: {MotorPart.ownerDriverPa: MotorPartCover()}),
      ),
      isFalse,
    );
  });

  test('parts premiums add up', () {
    expect(
      partsPremiumPaise(
        const MotorDetails(
          parts: {
            MotorPart.thirdParty: MotorPartCover(premiumPaise: 309400),
            MotorPart.ownDamage: MotorPartCover(premiumPaise: 750000),
          },
        ),
      ),
      1059400,
    );
    expect(partsPremiumPaise(const MotorDetails()), isNull);
  });

  test('search finds a vehicle by its number, with or without spaces', () {
    final policy = _motor(const MotorDetails(registrationNumber: 'PB10AB1234'));
    for (final query in ['pb10ab', 'PB 10 AB 1234', '1234']) {
      expect(
        searchPolicies([policy], clientNames: const {}, query: query),
        hasLength(1),
        reason: query,
      );
    }
    expect(
      searchPolicies([policy], clientNames: const {}, query: '-'),
      isEmpty,
    );
  });

  test('motor details survive saving and loading', () {
    final details = MotorDetails(
      registrationNumber: 'PB10AB1234',
      vehicleType: VehicleType.car,
      makeModel: 'Maruti Swift VXi',
      manufactureYear: 2021,
      fuel: FuelType.petrol,
      parts: {
        MotorPart.thirdParty: MotorPartCover(
          premiumPaise: 309400,
          expiry: DateTime.utc(2026, 12, 10),
        ),
        MotorPart.ownDamage: MotorPartCover(expiry: DateTime.utc(2026, 12, 10)),
      },
      ownerPaExempt: true,
      idvPaise: 52000000,
      ncbPercent: 25,
      addOnIds: const ['zeroDep', 'roadside'],
    );
    final loaded = Policy.fromMap('p1', _motor(details).toMap()).motor!;
    expect(loaded.toMap(), details.toMap());
    expect(loaded.parts.keys, [MotorPart.thirdParty, MotorPart.ownDamage]);
  });
}
