import 'package:binone/core/utils/dates.dart';
import 'package:binone/core/utils/formatters.dart';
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

// The app works out dues from the real date, so these policies are placed
// relative to today.
final _today = todayInIndia();

/// A yearly policy whose unpaid premium was due [daysAgo] days ago (a
/// negative number = due in the future).
Policy _policyDue(String id, int daysAgo, {String clientId = 'c1'}) {
  final due = _today.subtract(Duration(days: daysAgo));
  return samplePolicy(
    id: id,
    clientId: clientId,
    policyNumber: 'P$id',
    startDate: addYears(due, -3),
    paidUpTo: addYears(due, -1),
  );
}

/// The "Mark paid" button inside the payment pop-up.
final _dialogMarkPaid = find.descendant(
  of: find.byType(AlertDialog),
  matching: find.text('Mark paid'),
);

Future<FakeData> _pump(WidgetTester tester, List<Policy> policies) {
  return pumpApp(
    tester,
    codes: FakeCodesRepository([licCode]),
    clients: FakeClientsRepository([
      sampleClient('c1', 'Ravi Test'),
      sampleClient('c2', 'Asha Test'),
    ]),
    policies: FakePoliciesRepository(policies),
  );
}

void main() {
  testWidgets('nothing due shows "All clear"', (tester) async {
    await _pump(tester, [_policyDue('later', -90)]);
    await openTab(tester, 'Dues');

    expect(find.text('All clear! 🎉'), findsOneWidget);
  });

  testWidgets('dues are grouped by urgency with the total', (tester) async {
    await _pump(tester, [
      _policyDue('grace', 10),
      _policyDue('week', -3, clientId: 'c2'),
      _policyDue('lapsed', 60),
    ]);
    await openTab(tester, 'Dues');

    // Lapsed premiums aren't counted as collectable: 2 × ₹25,000.
    expect(find.text(formatRupees(5000000)), findsOneWidget);
    expect(find.text('Overdue · in grace'), findsWidgets);
    expect(find.textContaining('20 days of grace left'), findsOneWidget);
    // Further down the list:
    await scrollTo(tester, find.text('This week'));
    await scrollTo(tester, find.text('Lapsed · needs revival'));
    expect(find.text('Lapsed · needs revival'), findsOneWidget);
  });

  testWidgets('marking a due premium paid clears it', (tester) async {
    final app = await _pump(tester, [_policyDue('grace', 10)]);
    await openTab(tester, 'Dues');

    await tapOn(tester, find.text('Mark paid'));
    expect(find.text('Premium paid'), findsOneWidget);
    await tapOn(tester, find.text('Cash'));
    await tapOn(tester, _dialogMarkPaid);

    final payment = app.policies.payments.single;
    expect(payment.amountPaise, 2500000);
    expect(payment.dueDate, _today.subtract(const Duration(days: 10)));
    expect(app.policies.byId('grace').paidUpTo, payment.dueDate);
    expect(find.textContaining('Premium recorded'), findsOneWidget);
    expect(find.text('All clear! 🎉'), findsOneWidget);
  });

  testWidgets('the policy page shows the status and can undo a payment', (
    tester,
  ) async {
    final app = await _pump(tester, [_policyDue('grace', 10)]);
    await openTab(tester, 'Policies');
    await tapOn(tester, find.text('LIC · Pgrace'));

    expect(find.text('In grace'), findsWidgets);
    await tapOn(tester, find.widgetWithText(FilledButton, 'Mark paid'));
    await tapOn(tester, _dialogMarkPaid);
    expect(find.text('In force'), findsWidgets);

    await tapOn(tester, find.byTooltip('Remove this payment'));
    await tapOn(tester, find.text('Remove'));
    expect(app.policies.payments, isEmpty);
    // Back to the previous "paid up to", so the premium is unpaid again.
    expect(
      app.policies.byId('grace').paidUpTo,
      addYears(_today.subtract(const Duration(days: 10)), -1),
    );
  });

  testWidgets('Remind asks English or Hindi', (tester) async {
    await _pump(tester, [_policyDue('grace', 10)]);
    await openTab(tester, 'Dues');

    await tapOn(tester, find.text('Remind'));
    expect(find.text('English'), findsOneWidget);
    expect(find.text('हिंदी (Hindi)'), findsOneWidget);
  });
}
