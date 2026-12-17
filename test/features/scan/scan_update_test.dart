import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/scan/scan_rules.dart';
import 'package:binone/features/scan/scan_update_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/fake_scan.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';
import 'scan_samples.dart';

/// The saved policy the illustration belongs to: no money-backs or
/// maturity yet, regular pay over 20 years.
Policy _saved() => samplePolicy(
  startDate: DateTime.utc(2020, 4, 1),
  policyTermYears: 20,
  sumAssuredPaise: 50000000,
  paidUpTo: DateTime.utc(2026, 4, 1),
);

void main() {
  final today = DateTime.utc(2026, 11, 12);

  ScanDraft draftFor(Policy saved) => buildScanDraft(
    illustrationScan(),
    clientId: saved.clientId,
    clients: [sampleClient('c1', 'Ravi Test')],
    today: today,
    knownStart: saved.startDate,
  );

  test('money-backs by policy year get dates from the saved start', () {
    final draft = draftFor(_saved());
    expect(draft.policy.survivalBenefits.map((b) => b.date), [
      DateTime.utc(2025, 4, 1),
      DateTime.utc(2030, 4, 1),
    ]);
    // The year-15 row had no amount and is skipped.
    expect(draft.policy.survivalBenefits, hasLength(2));
  });

  test('only real changes are proposed; empty fields are pre-ticked', () {
    final saved = _saved();
    final updates = proposeUpdates(
      saved,
      draftFor(saved).policy,
      premiumFound: false,
    );
    expect(
      {for (final u in updates) u.field: u.fillsEmpty},
      {
        ScanUpdateField.survivalBenefits: true,
        ScanUpdateField.maturity: true,
        ScanUpdateField.premiumPayingTerm: true,
        ScanUpdateField.planName: true,
      },
    );
    // Same sum assured and term: not proposed. No premium on the document.
  });

  test('applying ticked changes keeps everything else', () {
    final saved = _saved();
    final updates = proposeUpdates(
      saved,
      draftFor(saved).policy,
      premiumFound: false,
    );
    final updated = applyUpdates(saved, [
      for (final u in updates)
        if (u.field != ScanUpdateField.planName) u,
    ]);
    expect(updated.survivalBenefits, hasLength(2));
    expect(updated.maturityType, MaturityType.nonGuaranteed);
    expect(updated.maturityAt8Paise, 56000000);
    expect(updated.premiumPayingTermYears, 15);
    expect(updated.payType, PremiumPayType.limited);
    // Not ticked / not on the document: unchanged.
    expect(updated.planName, isNull);
    expect(updated.policyNumber, saved.policyNumber);
    expect(updated.premiumPaise, saved.premiumPaise);
    expect(updated.paidUpTo, saved.paidUpTo);
    expect(updated.id, saved.id);
  });

  testWidgets('scan an illustration into an existing policy', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([_saved()]),
      scan: FakeScanService(result: illustrationScan()),
    );
    await openTab(tester, 'Policies');
    await tapOn(tester, find.text('LIC · 123456789'));
    await tapOn(tester, find.byTooltip('Update from document'));
    await tapOn(tester, find.text('Choose PDF'));
    await tapOn(tester, find.byType(CheckboxListTile));
    await tapOn(tester, find.text('Read document'));

    // Each change shows what's saved now and what the document says.
    expect(find.text('Money coming back'), findsOneWidget);
    expect(find.textContaining('Now: — (not saved yet)'), findsWidgets);
    // Leave the plan name as it is.
    await tapOn(tester, find.widgetWithText(CheckboxListTile, 'Plan'));
    await tapOn(tester, find.text('Save 3 changes'));

    final saved = app.policies.byId('p1');
    expect(saved.survivalBenefits, hasLength(2));
    expect(saved.maturityAt4Paise, 41000000);
    expect(saved.planName, isNull);
    // Back on the policy page, which now shows the money-backs.
    expect(find.text('Money'), findsOneWidget);
  });
}
