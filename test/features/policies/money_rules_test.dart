import 'package:binone/core/utils/dates.dart';
import 'package:binone/features/policies/domain/money_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

/// A 15-year money-back from 1 Apr 2016, ₹25,000 a year, ₹5,00,000 sum
/// assured: money-backs after 5 and 10 years, maturity after 15.
Policy _moneyBack({DateTime? paidUpTo, PolicyStatus? status}) => samplePolicy(
  startDate: DateTime.utc(2016, 4, 1),
  policyTermYears: 15,
  sumAssuredPaise: 50000000,
  maturityGuaranteedPaise: 30000000,
  paidUpTo: paidUpTo ?? DateTime.utc(2026, 4, 1),
  status: status ?? PolicyStatus.inForce,
  survivalBenefits: [
    SurvivalBenefit(date: DateTime.utc(2021, 4, 1), amountPaise: 7500000),
    SurvivalBenefit(date: DateTime.utc(2026, 4, 1), amountPaise: 7500000),
  ],
);

void main() {
  final today = DateTime.utc(2026, 11, 12);

  test('premiums paid and still to pay', () {
    final progress = premiumProgress(_moneyBack())!;
    expect(progress.paidCount, 11);
    expect(progress.payableCount, 15);
    expect(progress.paidPaise, 11 * 2500000);
    expect(progress.remainingCount, 4);
    expect(progress.remainingPaise(2500000), 4 * 2500000);
  });

  test('money-backs and maturity in date order, marked by state', () {
    final payouts = payoutsOf(_moneyBack());
    expect(payouts.map((p) => p.kind), [
      PayoutKind.moneyBack,
      PayoutKind.moneyBack,
      PayoutKind.maturity,
    ]);
    expect(payouts.last.date, DateTime.utc(2031, 4, 1));
    expect(payouts.last.amountPaise, 30000000);
    expect(payouts.map((p) => payoutState(p, payouts, today)), [
      PayoutState.received,
      PayoutState.received,
      PayoutState.next,
    ]);
  });

  test('a non-guaranteed maturity keeps its 4% and 8% figures', () {
    final policy = samplePolicy(
      startDate: DateTime.utc(2020, 1, 1),
      policyTermYears: 10,
    );
    final ulip = Policy(
      clientId: policy.clientId,
      insurerId: policy.insurerId,
      insurerName: policy.insurerName,
      policyNumber: policy.policyNumber,
      type: PolicyType.life,
      status: PolicyStatus.inForce,
      startDate: policy.startDate,
      premiumPaise: policy.premiumPaise,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 10,
      maturityType: MaturityType.nonGuaranteed,
      maturityAt4Paise: 80000000,
      maturityAt8Paise: 95000000,
      source: policy.source,
    );
    final maturity = payoutsOf(ulip).single;
    expect(maturity.amountPaise, isNull);
    expect(maturity.lowPaise, 80000000);
    // Totals count the lower figure.
    expect(maturity.countedPaise, 80000000);
  });

  test('surrendered policies pay nothing more', () {
    expect(payoutsOf(_moneyBack(status: PolicyStatus.surrendered)), isEmpty);
  });

  test('upcoming payouts across policies, within a window', () {
    final other = samplePolicy(
      id: 'p2',
      startDate: DateTime.utc(2010, 12, 1),
      policyTermYears: 16,
      maturityGuaranteedPaise: 10000000,
    );
    final soon = upcomingPayouts(
      [_moneyBack(), other],
      today,
      until: today.add(const Duration(days: 30)),
    );
    expect(soon.single.policy.id, 'p2');
    expect(soon.single.date, DateTime.utc(2026, 12, 1));
  });

  testWidgets('the policy page shows the money; Home lists payouts soon', (
    tester,
  ) async {
    final today = todayInIndia();
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([
        samplePolicy(
          startDate: addYears(today.add(const Duration(days: 10)), -15),
          policyTermYears: 15,
          maturityGuaranteedPaise: 30000000,
          paidUpTo: addYears(today.add(const Duration(days: 10)), -1),
        ),
      ]),
    );

    // Home: maturity in 10 days is on the money-backs & maturities list.
    await tapOn(tester, find.text('Money-backs & maturities'));
    expect(find.text('Ravi Test'), findsOneWidget);
    expect(find.textContaining('Maturity · ₹3,00,000'), findsOneWidget);

    // Its policy page shows the Money card.
    await tapOn(tester, find.text('Ravi Test'));
    expect(find.text('Money'), findsOneWidget);
    expect(find.text('All paid ✓'), findsOneWidget);
    expect(find.textContaining('next'), findsWidgets);
  });
}
