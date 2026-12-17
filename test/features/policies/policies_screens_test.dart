import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

/// Opens Ravi's page and the Add policy form, then fills the required
/// fields. Doesn't press Save.
Future<void> _startPolicyForRavi(WidgetTester tester) async {
  await openTab(tester, 'Clients');
  await tapOn(tester, find.text('Ravi Test'));
  await tapOn(tester, find.text('Add policy'));
  await chooseCompany(tester, 'LIC', label: 'Company *');
  await enterField(tester, 'Policy number *', '987 654 321');
  await _choosePlanKind(tester, 'Savings (endowment / money-back)');
  await enterField(tester, 'Start date (DOC) *', '01042020');
  await enterField(tester, 'Premium per instalment (₹) *', '25,000');
  await enterField(tester, 'Policy term (years)', '20');
}

Future<void> _choosePlanKind(WidgetTester tester, String kind) async {
  await tapOn(tester, find.widgetWithText(InputDecorator, 'Plan kind *'));
  await tester.tap(find.widgetWithText(ListTile, kind));
  await tester.pumpAndSettle();
}

Future<FakeData> _pumpWithRavi(
  WidgetTester tester, {
  List<Policy> policies = const [],
}) {
  return pumpApp(
    tester,
    codes: FakeCodesRepository([licCode]),
    clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
    policies: FakePoliciesRepository(policies),
  );
}

void main() {
  testWidgets('adds a policy and asks who sold it', (tester) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);

    await tapOn(tester, find.text('Save'));
    expect(find.text('Who sold this policy?'), findsOneWidget);
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final saved = app.policies.policies.single;
    expect(saved.clientId, 'c1');
    expect(saved.policyNumber, '987654321');
    expect(saved.premiumPaise, 2500000);
    expect(saved.startDate, DateTime.utc(2020, 4, 1));
    expect(saved.policyTermYears, 20);
    expect(saved.paymentMode, PaymentMode.yearly);
    expect(saved.source.codeId, 'code-lic');

    // Opens the new policy, showing the calculated maturity date.
    expect(find.text('No. 987654321'), findsOneWidget);
    // Maturity shows in the key facts (and again under Benefits).
    expect(find.text('01-04-2040'), findsWidgets);
  });

  testWidgets('an online policy saves the platform it came from', (
    tester,
  ) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);

    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('Online'));
    await tapOn(tester, find.text('PolicyBazaar'));
    await tapOn(tester, find.text('OK'));

    final saved = app.policies.policies.single;
    expect(saved.source.kind, SourceKind.online);
    expect(saved.source.platform, 'PolicyBazaar');
  });

  testWidgets('a health policy shows no riders, maturity or payouts', (
    tester,
  ) async {
    await _pumpWithRavi(tester);
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.text('Add policy'));

    expect(find.text('Add rider'), findsOneWidget);
    // Choosing Health opens its plan kinds straight away.
    await tapOn(tester, find.text('Health'));
    expect(find.text('Family floater'), findsOneWidget);
    await tester.tap(find.text('Family floater'));
    await tester.pumpAndSettle();

    expect(find.text('Add rider'), findsNothing);
    expect(find.text('Add payout'), findsNothing);
    expect(find.text('Premium payment'), findsNothing);
    expect(
      find.widgetWithText(TextFormField, 'Sum insured (₹, optional)'),
      findsOneWidget,
    );
  });

  testWidgets('non-guaranteed maturity takes the 4% and 8% amounts', (
    tester,
  ) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);

    // Guaranteed is the default for a savings plan: one amount.
    expect(
      find.widgetWithText(
        TextFormField,
        'Guaranteed maturity amount (₹, optional)',
      ),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Non-guaranteed'));
    await enterField(
      tester,
      'At 4% a year (₹, from the illustration)',
      '700000',
    );
    await enterField(
      tester,
      'At 8% a year (₹, from the illustration)',
      '950000',
    );
    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final saved = app.policies.policies.single;
    expect(saved.maturityType, MaturityType.nonGuaranteed);
    expect(saved.maturityAt4Paise, 70000000);
    expect(saved.maturityAt8Paise, 95000000);
    expect(saved.maturityGuaranteedPaise, isNull);
  });

  testWidgets('a pension plan asks how much pension', (tester) async {
    await _pumpWithRavi(tester);
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.text('Add policy'));
    await _choosePlanKind(tester, 'Pension plan');

    await scrollTo(
      tester,
      find.widgetWithText(TextFormField, 'Pension amount (₹, optional)'),
    );
    expect(find.text('Pension paid every'), findsOneWidget);
    expect(find.text('Add payout'), findsNothing);
  });

  testWidgets('a policy number can be used only once per company', (
    tester,
  ) async {
    final app = await _pumpWithRavi(
      tester,
      policies: [
        samplePolicy(id: 'old', clientId: 'c1', policyNumber: '987654321'),
      ],
    );
    await _startPolicyForRavi(tester);
    await tapOn(tester, find.text('Save'));

    expect(
      find.text('This policy number already exists for LIC.'),
      findsOneWidget,
    );
    expect(app.policies.policies, hasLength(1));
  });

  testWidgets('the insured person can be added as a new client on the spot', (
    tester,
  ) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);

    await tapOn(tester, find.text('Someone else'));
    await tapOn(
      tester,
      find.widgetWithText(InputDecorator, 'Insured person *'),
    );
    await tapOn(tester, find.text('Add new client'));

    // The client form opens; saving it comes back to the policy.
    await enterField(tester, 'Full name', 'Karan Test');
    await enterField(tester, 'Mobile number', '9811111111');
    await enterField(tester, 'Date of birth', '01052012');
    await tapOn(tester, find.text('Male'));
    await tapOn(tester, find.byType(CheckboxListTile));
    await tapOn(tester, find.text('Save'));

    expect(find.text('Karan Test'), findsOneWidget);
    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final karan = app.clients.byName('Karan Test');
    expect(app.policies.policies.single.insured?.clientId, karan.id);
  });

  testWidgets('payouts can be filled from a pattern', (tester) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);
    await enterField(tester, 'Sum assured (₹, optional)', '1000000');

    await tapOn(tester, find.text('Fill by pattern'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'First payout after (years)'),
      '5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Then every (years)'),
      '5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '% of sum assured each time'),
      '15',
    );
    await tapOn(tester, find.text('OK'));
    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final payouts = app.policies.policies.single.survivalBenefits;
    expect(payouts, hasLength(3)); // years 5, 10, 15 of a 20-year term
    expect(payouts.first.amountPaise, 15000000); // ₹1,50,000
  });

  testWidgets('nominee shares must add up to 100%', (tester) async {
    final app = await _pumpWithRavi(tester);
    await _startPolicyForRavi(tester);

    await tapOn(tester, find.text('Add nominee'));
    await tester.enterText(
      find.widgetWithText(TextFormField, "Nominee's name"),
      'Asha Test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Share (%)'),
      '60',
    );
    await tapOn(tester, find.text('OK'));
    await tapOn(tester, find.text('Save'));

    expect(
      find.text('Nominee shares add up to 60%. They must total 100%.'),
      findsOneWidget,
    );
    expect(find.text('Who sold this policy?'), findsNothing);
    expect(app.policies.policies, isEmpty);
  });

  testWidgets('Policies tab lists and searches policies', (tester) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('c1', 'Ravi Test'),
        sampleClient('c2', 'Asha Test'),
      ]),
      policies: FakePoliciesRepository([
        samplePolicy(id: 'p1', clientId: 'c1', policyNumber: '111'),
        samplePolicy(
          id: 'p2',
          clientId: 'c2',
          policyNumber: '222',
          insurerName: 'Niva Bupa',
          type: PolicyType.health,
        ),
      ]),
    );
    await openTab(tester, 'Policies');

    expect(find.text('LIC · 111'), findsOneWidget);
    expect(find.text('Niva Bupa · 222'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'asha');
    await tester.pumpAndSettle();

    expect(find.text('LIC · 111'), findsNothing);
    expect(find.text('Niva Bupa · 222'), findsOneWidget);
  });

  testWidgets('a client with policies cannot be deleted', (tester) async {
    final app = await _pumpWithRavi(
      tester,
      policies: [samplePolicy(clientId: 'c1')],
    );
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.byTooltip('Edit client'));
    await tapOn(tester, find.byTooltip('Delete client'));

    expect(find.textContaining('has policies'), findsOneWidget);
    expect(app.clients.clients, hasLength(1));
  });

  testWidgets('Clients filter by where their policies came from', (
    tester,
  ) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('c1', 'Ravi Test'),
        sampleClient('c2', 'Asha Test'),
        sampleClient('c3', 'Mohan Sample'), // no policies yet
      ]),
      policies: FakePoliciesRepository([
        samplePolicy(id: 'p1', clientId: 'c1'),
        samplePolicy(
          id: 'p2',
          clientId: 'c2',
          source: const PolicySource.online(platform: 'PolicyBazaar'),
        ),
      ]),
    );
    await openTab(tester, 'Clients');

    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Online'));
    expect(find.text('Asha Test'), findsOneWidget);
    expect(find.text('Ravi Test'), findsNothing);
    expect(find.text('Mohan Sample'), findsNothing);

    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Me · LIC · TEST123'));
    expect(find.text('Ravi Test'), findsOneWidget);
    expect(find.text('Asha Test'), findsNothing);
  });

  testWidgets('a family floater adds the whole family in one tap', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('c1', 'Ravi Test'),
        sampleClient(
          'c2',
          'Sita Test',
          familyHeadId: 'c1',
          relation: FamilyRelation.spouse,
        ),
        sampleClient(
          'c3',
          'Anu Test',
          familyHeadId: 'c1',
          relation: FamilyRelation.daughter,
        ),
      ]),
    );
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.text('Add policy'));
    await chooseCompany(tester, 'LIC', label: 'Company *');
    await enterField(tester, 'Policy number *', 'HF 1001');
    await tapOn(tester, find.text('Health'));
    await tester.tap(find.text('Family floater'));
    await tester.pumpAndSettle();
    await enterField(tester, 'Start date (DOC) *', '01042025');
    await enterField(tester, 'Premium per instalment (₹) *', '18,500');
    await enterField(tester, 'Sum insured (₹, optional)', '5,00,000');
    await enterField(tester, 'No-claim bonus earned (₹, optional)', '50,000');

    // Waiting periods are already filled with the usual values.
    expect(find.textContaining('Usual values filled'), findsOneWidget);
    await tapOn(tester, find.text('Add whole family (2)'));
    expect(find.text('Sita Test'), findsOneWidget);
    expect(find.text('Anu Test'), findsOneWidget);

    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final saved = app.policies.policies.single;
    expect(saved.insured, isNull);
    final health = saved.health!;
    expect(
      health.members.map((m) => m.person.clientId),
      unorderedEquals(['c1', 'c2', 'c3']),
    );
    expect(health.bonusPaise, 5000000);
    expect(health.initialWaitingDays, 30);
    expect(health.preExistingWaitingMonths, 36);
    expect(health.specificWaitingMonths, 24);

    // The policy page shows the total cover and the waiting timeline.
    // Total cover: in the key facts and on the health card.
    expect(find.text('₹5,50,000'), findsWidgets);
    await scrollTo(tester, find.text('Pre-existing illnesses covered'));
    expect(find.text('From 01-04-2028'), findsOneWidget);
  });
}
