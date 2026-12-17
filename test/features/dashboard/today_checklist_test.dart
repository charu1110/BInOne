import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/dashboard/today_checklist.dart';
import 'package:binone/features/followups/follow_up.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  final today = DateTime.utc(2026, 11, 11);
  final asha = Client(
    id: 'c1',
    name: 'Asha Test',
    mobile: '+919876500001',
    dateOfBirth: DateTime.utc(1980, 11, 11),
    consentAt: DateTime.utc(2026),
    weddingAnniversary: DateTime.utc(2005, 11, 11),
  );

  List<TodayKind> kinds({
    List<Policy> policies = const [],
    List<FollowUp> followUps = const [],
    List<Client>? clients,
  }) => [
    for (final item in todayChecklist(
      policies: policies,
      clients: clients ?? [asha],
      followUps: followUps,
      today: today,
    ))
      item.kind,
  ];

  test('birthday and wedding anniversary today', () {
    expect(kinds(), [TodayKind.birthday, TodayKind.wedding]);
  });

  test('only today: tomorrow\'s birthday is not listed', () {
    final later = Client(
      id: 'c2',
      name: 'Ravi Test',
      mobile: '+919876500002',
      dateOfBirth: DateTime.utc(1980, 11, 12),
      consentAt: DateTime.utc(2026),
    );
    expect(kinds(clients: [later]), isEmpty);
  });

  test('last day of grace, due today, maturity and money-back', () {
    final items = kinds(
      clients: [],
      policies: [
        // Due 12 Oct, 30 days of grace → last day today.
        samplePolicy(
          id: 'grace',
          startDate: DateTime.utc(2020, 10, 12),
          paidUpTo: DateTime.utc(2025, 10, 12),
        ),
        samplePolicy(
          id: 'due',
          startDate: DateTime.utc(2020, 11, 11),
          paidUpTo: DateTime.utc(2025, 11, 11),
        ),
        // 20-year term from 11 Nov 2006 matures today.
        samplePolicy(
          id: 'mature',
          startDate: DateTime.utc(2006, 11, 11),
          policyTermYears: 20,
          paidUpTo: DateTime.utc(2025, 11, 11),
        ),
        samplePolicy(
          id: 'moneyback',
          startDate: DateTime.utc(2016, 1, 1),
          paidUpTo: DateTime.utc(2026, 1, 1),
          survivalBenefits: [
            SurvivalBenefit(date: today, amountPaise: 5000000),
          ],
        ),
      ],
    );
    expect(
      items,
      containsAll([
        TodayKind.lastDay,
        TodayKind.dueToday,
        TodayKind.maturity,
        TodayKind.survivalBenefit,
      ]),
    );
    // Most urgent first.
    expect(items.first, TodayKind.lastDay);
  });

  test('a car expiring today is its last day, not "due today"', () {
    final car = samplePolicy(
      id: 'car',
      type: PolicyType.motor,
      startDate: DateTime.utc(2025, 11, 12),
      paidUpTo: DateTime.utc(2025, 11, 12),
      motor: MotorDetails(
        parts: {MotorPart.ownDamage: MotorPartCover(expiry: today)},
      ),
    );
    expect(kinds(clients: [], policies: [car]), [TodayKind.lastDay]);
  });

  test('follow-ups for today and older open ones, not future or done', () {
    final items = kinds(
      clients: [],
      followUps: [
        FollowUp(date: today, note: 'Quote'),
        FollowUp(date: DateTime.utc(2026, 11, 1), note: 'Old'),
        FollowUp(date: DateTime.utc(2026, 11, 12), note: 'Tomorrow'),
        FollowUp(date: today, note: 'Done', done: true),
      ],
    );
    expect(items, [TodayKind.followUp, TodayKind.followUp]);
  });
}
