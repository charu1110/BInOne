import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  final today = DateTime.utc(2026, 11, 7);

  group('due dates', () {
    test('next unpaid due follows "paid up to"', () {
      final policy = samplePolicy(
        startDate: DateTime.utc(2020, 3, 10),
        paidUpTo: DateTime.utc(2026, 3, 10),
      );
      expect(nextUnpaidDue(policy), DateTime.utc(2027, 3, 10));
    });

    test('nothing paid yet: the start date is due', () {
      expect(
        nextUnpaidDue(samplePolicy(startDate: DateTime.utc(2026, 4, 1))),
        DateTime.utc(2026, 4, 1),
      );
    });

    test('monthly keeps the 31st (or month end) without drifting', () {
      final policy = samplePolicy(
        startDate: DateTime.utc(2025, 1, 31),
        paymentMode: PaymentMode.monthly,
        paidUpTo: DateTime.utc(2026, 10, 31),
      );
      expect(nextUnpaidDue(policy), DateTime.utc(2026, 11, 30));
    });

    test('limited pay: nothing due after the premium-paying term', () {
      final policy = samplePolicy(
        startDate: DateTime.utc(2015, 6, 1),
        payType: PremiumPayType.limited,
        premiumPayingTermYears: 10,
        policyTermYears: 20,
        paidUpTo: DateTime.utc(2024, 6, 1), // the 10th and last premium
      );
      expect(nextUnpaidDue(policy), isNull);
    });

    test('single pay has no dues', () {
      expect(
        nextUnpaidDue(
          samplePolicy(payType: PremiumPayType.single, paymentMode: null),
        ),
        isNull,
      );
    });

    test('latestDueOnOrBefore gives the default "paid up to"', () {
      final policy = samplePolicy(startDate: DateTime.utc(2020, 3, 10));
      expect(latestDueOnOrBefore(policy, today), DateTime.utc(2026, 3, 10));
      expect(
        latestDueOnOrBefore(
          samplePolicy(startDate: DateTime.utc(2027, 1, 1)),
          today,
        ),
        isNull,
      );
    });

    test('dueBefore steps back one premium', () {
      final policy = samplePolicy(startDate: DateTime.utc(2020, 3, 10));
      expect(
        dueBefore(policy, DateTime.utc(2026, 3, 10)),
        DateTime.utc(2025, 3, 10),
      );
      expect(dueBefore(policy, DateTime.utc(2020, 3, 10)), isNull);
    });
  });

  group('policyState', () {
    // Yearly, due 1 Nov every year.
    Policy duePolicy({DateTime? paidUpTo, PaymentMode? mode}) => samplePolicy(
      startDate: DateTime.utc(2020, 11, 1),
      paymentMode: mode ?? PaymentMode.yearly,
      paidUpTo: paidUpTo,
    );

    test('paid up to date: in force with the next due', () {
      final state = policyState(
        duePolicy(paidUpTo: DateTime.utc(2026, 11, 1)),
        today,
      );
      expect(state.status, LiveStatus.inForce);
      expect(state.nextDue, DateTime.utc(2027, 11, 1));
    });

    test('due date passed, within 30 days: in grace', () {
      final state = policyState(
        duePolicy(paidUpTo: DateTime.utc(2025, 11, 1)),
        today,
      );
      expect(state.status, LiveStatus.inGrace);
      expect(state.graceEnd, DateTime.utc(2026, 12, 1));
      expect(state.graceDaysLeft(today), 24);
    });

    test('grace over: lapsed', () {
      final state = policyState(
        duePolicy(paidUpTo: DateTime.utc(2024, 11, 1)),
        today,
      );
      expect(state.status, LiveStatus.lapsed);
    });

    test('monthly has 15 days of grace', () {
      final policy = samplePolicy(
        startDate: DateTime.utc(2026, 1, 20),
        paymentMode: PaymentMode.monthly,
        paidUpTo: DateTime.utc(2026, 9, 20),
      );
      // Due 20 Oct, grace to 4 Nov — today (7 Nov) is past it.
      expect(policyState(policy, today).status, LiveStatus.lapsed);
    });

    test('motor has no grace', () {
      final policy = samplePolicy(
        type: PolicyType.motor,
        kindId: null,
        startDate: DateTime.utc(2025, 11, 5),
        policyTermYears: null,
        paidUpTo: DateTime.utc(2025, 11, 5),
      );
      expect(policyState(policy, today).status, LiveStatus.expired);
    });

    test('maturity date reached: matured', () {
      final policy = samplePolicy(
        startDate: DateTime.utc(2006, 4, 1),
        policyTermYears: 20,
        paidUpTo: DateTime.utc(2025, 4, 1),
      );
      expect(policyState(policy, today).status, LiveStatus.matured);
    });

    test('paid-up / surrendered / claimed set by the agent win', () {
      for (final (stored, live) in [
        (PolicyStatus.paidUp, LiveStatus.paidUp),
        (PolicyStatus.surrendered, LiveStatus.surrendered),
        (PolicyStatus.claimed, LiveStatus.claimed),
      ]) {
        final state = policyState(samplePolicy(status: stored), today);
        expect(state.status, live);
        expect(state.nextDue, isNull);
      }
    });
  });

  test('collectDues sorts policies into the lists', () {
    Policy due(String id, DateTime nextDue, {DateTime? paidUpTo}) =>
        samplePolicy(
          id: id,
          startDate: nextDue,
          // Paid up to the year before, so [nextDue] is the next one.
          paidUpTo: paidUpTo,
        );

    final items = collectDues([
      due('today', DateTime.utc(2026, 11, 7)),
      due('week', DateTime.utc(2026, 11, 12)),
      due('month', DateTime.utc(2026, 11, 30)),
      due('later', DateTime.utc(2027, 2, 1)),
      due('grace', DateTime.utc(2026, 10, 20)),
      due('lapsed', DateTime.utc(2026, 9, 1)),
    ], today);

    expect(
      {for (final item in items) item.policy.id: item.bucket},
      {
        'today': DueBucket.dueSoon,
        'week': DueBucket.dueSoon,
        'month': DueBucket.dueSoon,
        'grace': DueBucket.inGrace,
        'lapsed': DueBucket.lapsed,
      },
    );
    // Lists in order; due soon is soonest first.
    expect(items.map((i) => i.policy.id), [
      'grace',
      'today',
      'week',
      'month',
      'lapsed',
    ]);
  });

  test('motor has no grace: it expires the day after its expiry', () {
    final car = samplePolicy(
      id: 'car',
      type: PolicyType.motor,
      startDate: DateTime.utc(2025, 11, 7),
      paidUpTo: DateTime.utc(2025, 11, 7),
      motor: MotorDetails(
        parts: {
          MotorPart.ownDamage: MotorPartCover(
            expiry: DateTime.utc(2026, 11, 6),
          ),
        },
      ),
    );
    expect(
      policyState(car, DateTime.utc(2026, 11, 6)).status,
      LiveStatus.inForce,
    );
    final after = policyState(car, DateTime.utc(2026, 11, 7));
    expect(after.status, LiveStatus.expired);
    expect(
      collectDues([car], DateTime.utc(2026, 11, 7)).single.bucket,
      DueBucket.expired,
    );
  });

  test('a yearly health policy expires (not lapses) after its grace', () {
    final health = samplePolicy(
      id: 'h',
      type: PolicyType.health,
      startDate: DateTime.utc(2025, 9, 1),
      paidUpTo: DateTime.utc(2025, 9, 1),
    );
    expect(
      policyState(health, DateTime.utc(2026, 9, 20)).status,
      LiveStatus.inGrace,
    );
    expect(
      policyState(health, DateTime.utc(2026, 10, 2)).status,
      LiveStatus.expired,
    );
  });
}
