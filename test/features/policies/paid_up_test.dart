import 'package:binone/features/policies/domain/paid_up_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

/// 15-year yearly policy from 1 Apr 2018, ₹5,00,000 sum assured, premiums
/// paid for 2018–2023 (6 of 15).
Policy _stopped({
  DateTime? paidUpTo,
  DateTime? firstUnpaid,
  String kindId = 'savings',
  PaymentMode mode = PaymentMode.yearly,
}) => Policy(
  id: 'p1',
  clientId: 'c1',
  insurerId: 'lic',
  insurerName: 'LIC',
  policyNumber: '123456789',
  type: PolicyType.life,
  kindId: kindId,
  status: PolicyStatus.paidUp,
  startDate: DateTime.utc(2018, 4, 1),
  premiumPaise: 2500000,
  payType: PremiumPayType.regular,
  paymentMode: mode,
  policyTermYears: 15,
  sumAssuredPaise: 50000000,
  paidUpTo: paidUpTo ?? DateTime.utc(2023, 4, 1),
  firstUnpaidPremium: firstUnpaid,
  source: const PolicySource.myCode('code-lic'),
);

void main() {
  group('paid-up facts', () {
    test('counts premiums paid and estimates the paid-up sum assured', () {
      final facts = paidUpFacts(_stopped())!;
      expect(facts.premiumsPaid, 6);
      expect(facts.premiumsPayable, 15);
      expect(facts.fullYearsPaid, 6);
      expect(facts.firstUnpaid, DateTime.utc(2024, 4, 1));
      // ₹5,00,000 × 6 ÷ 15 = ₹2,00,000
      expect(facts.paidUpSumAssuredPaise, 20000000);
      expect(facts.mayHaveNoValue, isFalse);
      // FUP + 5 years.
      expect(facts.revivableUntil, DateTime.utc(2029, 4, 1));
    });

    test('the FUP from the company statement wins', () {
      final facts = paidUpFacts(
        _stopped(firstUnpaid: DateTime.utc(2024, 5, 15)),
      )!;
      expect(facts.firstUnpaid, DateTime.utc(2024, 5, 15));
      expect(facts.revivableUntil, DateTime.utc(2029, 5, 15));
    });

    test('only one year paid: warns it may have no paid-up value', () {
      final facts = paidUpFacts(_stopped(paidUpTo: DateTime.utc(2018, 4, 1)))!;
      expect(facts.premiumsPaid, 1);
      expect(facts.mayHaveNoValue, isTrue);
    });

    test('monthly premiums count in full years', () {
      // 18 monthly premiums: Apr 2018 – Sep 2019.
      final facts = paidUpFacts(
        _stopped(mode: PaymentMode.monthly, paidUpTo: DateTime.utc(2019, 9, 1)),
      )!;
      expect(facts.premiumsPaid, 18);
      expect(facts.premiumsPayable, 180);
      expect(facts.fullYearsPaid, 1);
    });

    test('ULIPs can usually be revived for 3 years', () {
      final facts = paidUpFacts(_stopped(kindId: 'ulip'))!;
      expect(facts.revivableUntil, DateTime.utc(2027, 4, 1));
    });

    test('not for health, motor or single premium', () {
      expect(
        paidUpFacts(samplePolicy(type: PolicyType.health, kindId: null)),
        isNull,
      );
      expect(
        paidUpFacts(
          samplePolicy(payType: PremiumPayType.single, paymentMode: null),
        ),
        isNull,
      );
    });
  });

  testWidgets('choosing Paid-up asks when premiums stopped, then saves', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([
        samplePolicy(
          startDate: DateTime.utc(2018, 4, 1),
          policyTermYears: 15,
          sumAssuredPaise: 50000000,
          paidUpTo: DateTime.utc(2025, 4, 1),
        ),
      ]),
    );
    await openTab(tester, 'Policies');
    await tapOn(tester, find.text('LIC · 123456789'));
    await tapOn(tester, find.byTooltip('Edit policy'));

    await tapOn(tester, find.text('Paid-up'));
    expect(find.text('Mark as paid-up'), findsOneWidget);
    final dialog = find.byType(AlertDialog);
    await tester.enterText(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(
          TextFormField,
          'Last premium paid (its due date)',
        ),
      ),
      '01042023',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('the app uses 01-04-2024'), findsOneWidget);
    await tapOn(
      tester,
      find.descendant(of: dialog, matching: find.text('Mark paid-up')),
    );

    // The form explains what paid-up means for this policy.
    expect(find.text('Premiums paid: 6 of 15'), findsOneWidget);
    expect(find.textContaining('₹2,00,000'), findsOneWidget);
    expect(find.textContaining('until 01-04-2029'), findsOneWidget);

    await tapOn(tester, find.text('Save'));
    final saved = app.policies.byId('p1');
    expect(saved.status, PolicyStatus.paidUp);
    expect(saved.paidUpTo, DateTime.utc(2023, 4, 1));
    expect(saved.firstUnpaidPremium, isNull);

    // The policy page says the same.
    expect(find.textContaining('reduced sum assured'), findsOneWidget);
    expect(find.text('First unpaid premium (FUP): 01-04-2024'), findsOneWidget);
  });

  testWidgets('cancelling keeps the status as it was', (tester) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([samplePolicy()]),
    );
    await openTab(tester, 'Policies');
    await tapOn(tester, find.text('LIC · 123456789'));
    await tapOn(tester, find.byTooltip('Edit policy'));

    await tapOn(tester, find.text('Paid-up'));
    await tapOn(tester, find.text('Cancel'));

    expect(find.textContaining('Premiums paid:'), findsNothing);
  });
}
