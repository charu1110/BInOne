import 'package:binone/core/utils/dates.dart';
import 'package:binone/core/utils/formatters.dart';
import 'package:binone/features/policies/domain/claim.dart';
import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

/// A car whose own damage and owner-driver cover end in 10 days.
Policy _car(DateTime today) {
  final expiry = today.add(const Duration(days: 10));
  final start = addYears(expiry, -1).add(const Duration(days: 1));
  return samplePolicy(
    id: 'car',
    type: PolicyType.motor,
    kindId: null,
    policyTermYears: null,
    insurerName: 'HDFC Ergo',
    policyNumber: 'OLD2025',
    startDate: start,
    paidUpTo: start,
    motor: MotorDetails(
      registrationNumber: 'PB10XY4321',
      parts: {
        MotorPart.thirdParty: MotorPartCover(expiry: addYears(expiry, 2)),
        MotorPart.ownerDriverPa: MotorPartCover(expiry: expiry),
        MotorPart.ownDamage: MotorPartCover(expiry: expiry),
      },
      idvPaise: 112000000,
      ncbPercent: 25,
    ),
  );
}

Future<FakeData> _pump(WidgetTester tester, DateTime today) => pumpApp(
  tester,
  codes: FakeCodesRepository([licCode]),
  clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
  policies: FakePoliciesRepository([_car(today)]),
);

Future<void> _openCar(WidgetTester tester) async {
  await openTab(tester, 'Policies');
  await tapOn(tester, find.textContaining('OLD2025'));
}

void main() {
  testWidgets('renews a car: new number, NCB up, last year in history', (
    tester,
  ) async {
    final today = todayInIndia();
    final app = await _pump(tester, today);
    await _openCar(tester);

    // Motor shows Renew instead of Mark paid.
    expect(find.text('Mark paid'), findsNothing);
    await tapOn(tester, find.widgetWithText(FilledButton, 'Renew'));

    expect(find.text('NCB 25% → 35%'), findsOneWidget);
    await enterField(tester, 'Policy number *', 'NEW2026');
    await enterField(tester, 'Premium paid for the new term (₹)', '23,000');
    await tapOn(tester, find.text('Save renewal'));

    final renewed = app.policies.byId('car');
    final newStart = today.add(const Duration(days: 11));
    expect(renewed.policyNumber, 'NEW2026');
    expect(renewed.premiumPaise, 2300000);
    expect(renewed.startDate, newStart);
    expect(renewed.motor!.ncbPercent, 35);
    expect(
      renewed.motor!.parts[MotorPart.ownDamage]!.expiry,
      addYears(newStart, 1).subtract(const Duration(days: 1)),
    );
    expect(renewed.history.single.policyNumber, 'OLD2025');
    expect(app.policies.payments.single.dueDate, newStart);

    // Back on the policy page: the past year is listed.
    await scrollTo(tester, find.text('Past years'));
    expect(find.textContaining('OLD2025'), findsOneWidget);
  });

  testWidgets('a claim this year drops the NCB to 0 at renewal', (
    tester,
  ) async {
    final today = todayInIndia();
    final app = await _pump(tester, today);
    app.policies.claims.add(
      Claim(
        id: 'k1',
        policyId: 'car',
        clientId: 'c1',
        date: today.subtract(const Duration(days: 30)),
        status: ClaimStatus.settled,
      ),
    );
    await _openCar(tester);
    await tapOn(tester, find.widgetWithText(FilledButton, 'Renew'));

    expect(find.text('A claim is recorded for this year'), findsOneWidget);
    expect(find.text('NCB 25% → 0%'), findsOneWidget);
  });

  testWidgets('the Dues list offers Renew for a motor policy', (tester) async {
    await _pump(tester, todayInIndia());
    await openTab(tester, 'Dues');
    await tapOn(tester, find.text('Due in 30 days'));
    expect(find.widgetWithText(FilledButton, 'Renew'), findsOneWidget);
    expect(find.text('Mark paid'), findsNothing);
  });

  testWidgets('adds a claim from the policy page', (tester) async {
    final today = todayInIndia();
    final app = await _pump(tester, today);
    await _openCar(tester);

    await tapOn(tester, find.textContaining('Claims ·'));
    await tapOn(tester, find.text('Add claim'));
    final date = formatDate(today.subtract(const Duration(days: 3)));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date (admission / accident)'),
      date.replaceAll('-', ''),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Hospital / garage'),
      'City Motors',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Save'),
      ),
    );
    await tester.pumpAndSettle();

    final claim = app.policies.claims.single;
    expect(claim.policyId, 'car');
    expect(claim.status, ClaimStatus.filed);
    expect(claim.place, 'City Motors');
    // A motor claim is for the vehicle by default.
    expect(claim.claimFor, 'PB 10 XY 4321');
    expect(find.text('Claim saved'), findsOneWidget);
  });
}
