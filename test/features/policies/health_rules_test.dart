import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/policies/domain/health_details.dart';
import 'package:binone/features/policies/domain/health_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

Policy _health({
  HealthDetails health = const HealthDetails(),
  int? sumInsuredPaise = 50000000, // ₹5,00,000
  DateTime? startDate,
  PaymentMode paymentMode = PaymentMode.yearly,
}) => samplePolicy(
  type: PolicyType.health,
  kindId: 'familyFloater',
  policyTermYears: null,
  sumAssuredPaise: sumInsuredPaise,
  startDate: startDate ?? DateTime.utc(2025, 4, 1),
  paymentMode: paymentMode,
  health: health,
);

void main() {
  group('waiting periods', () {
    test('count from the start date of a new policy', () {
      final milestones = waitingMilestones(
        _health(
          health: const HealthDetails(
            initialWaitingDays: 30,
            preExistingWaitingMonths: 36,
            specificWaitingMonths: 24,
          ),
        ),
      );
      expect(
        {for (final m in milestones) m.kind: m.date},
        {
          WaitingKind.initial: DateTime.utc(2025, 5, 1),
          WaitingKind.preExisting: DateTime.utc(2028, 4, 1),
          WaitingKind.specificDiseases: DateTime.utc(2027, 4, 1),
          // IRDAI: 5 years of continuous cover.
          WaitingKind.moratorium: DateTime.utc(2030, 4, 1),
        },
      );
    });

    test('a ported policy counts from "covered since"', () {
      final milestones = waitingMilestones(
        _health(
          health: HealthDetails(
            coveredSince: DateTime.utc(2022, 1, 15),
            preExistingWaitingMonths: 36,
          ),
        ),
      );
      final preExisting = milestones.firstWhere(
        (m) => m.kind == WaitingKind.preExisting,
      );
      expect(preExisting.date, DateTime.utc(2025, 1, 15));
      expect(preExisting.isReached(DateTime.utc(2025, 1, 15)), isTrue);
      expect(preExisting.isReached(DateTime.utc(2025, 1, 14)), isFalse);
    });

    test('waiting periods left empty are not shown', () {
      final kinds = waitingMilestones(_health()).map((m) => m.kind);
      expect(kinds, [WaitingKind.moratorium]);
    });

    test('non-health policies have none', () {
      expect(waitingMilestones(samplePolicy()), isEmpty);
    });

    test('defaults stay within IRDAI limits', () {
      expect(
        usualPreExistingWaitingMonths,
        lessThanOrEqualTo(maxWaitingMonths),
      );
      expect(usualSpecificWaitingMonths, lessThanOrEqualTo(maxWaitingMonths));
    });
  });

  group('total cover', () {
    test('is the sum insured plus the bonus', () {
      expect(
        totalHealthCoverPaise(
          _health(health: const HealthDetails(bonusPaise: 25000000)),
        ),
        75000000,
      );
    });

    test('adds up members\' own cover when there is no shared one', () {
      expect(
        totalHealthCoverPaise(
          _health(
            sumInsuredPaise: null,
            health: const HealthDetails(
              members: [
                HealthMember(
                  person: InsuredPerson.client('c1'),
                  sumInsuredPaise: 30000000,
                ),
                HealthMember(
                  person: InsuredPerson.client('c2'),
                  sumInsuredPaise: 20000000,
                ),
              ],
            ),
          ),
        ),
        50000000,
      );
    });

    test('is unknown without any amount', () {
      expect(totalHealthCoverPaise(_health(sumInsuredPaise: null)), isNull);
    });
  });

  test('a 2-year plan paid yearly comes due every 2 years', () {
    final policy = _health(
      startDate: DateTime.utc(2025, 4, 1),
      health: const HealthDetails(periodYears: 2),
    ).copyWith(paidUpTo: DateTime.utc(2025, 4, 1));
    expect(nextUnpaidDue(policy), DateTime.utc(2027, 4, 1));
  });

  test('a 2-year plan paid monthly still comes due monthly', () {
    final policy = _health(
      startDate: DateTime.utc(2025, 4, 1),
      paymentMode: PaymentMode.monthly,
      health: const HealthDetails(periodYears: 2),
    ).copyWith(paidUpTo: DateTime.utc(2025, 4, 1));
    expect(nextUnpaidDue(policy), DateTime.utc(2025, 5, 1));
  });

  test('health details survive saving and loading', () {
    final details = HealthDetails(
      members: [
        const HealthMember(
          person: InsuredPerson.client('c1'),
          conditions: 'Diabetes',
        ),
        HealthMember(
          person: InsuredPerson.other(
            name: 'Kamla Test',
            dateOfBirth: DateTime.utc(1955, 2, 3),
            relation: FamilyRelation.mother,
          ),
          sumInsuredPaise: 30000000,
        ),
      ],
      periodYears: 3,
      bonusPaise: 10000000,
      coveredSince: DateTime.utc(2019, 6, 1),
      previousInsurer: 'Star Health',
      initialWaitingDays: 30,
      preExistingWaitingMonths: 24,
      specificWaitingMonths: 24,
      coPayPercent: 20,
      roomRentLimit: 'Single private room',
      deductiblePaise: 30000000,
    );
    final policy = _health(health: details);
    final loaded = Policy.fromMap('p1', policy.toMap()).health!;

    expect(loaded.toMap(), details.toMap());
    expect(loaded.members[1].person.name, 'Kamla Test');
    expect(loaded.members[1].person.relation, FamilyRelation.mother);
  });
}
