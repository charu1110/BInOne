import 'dart:convert';

import 'package:binone/core/utils/dates.dart';
import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/clients/domain/family_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:binone/features/reports/agent_profile.dart';
import 'package:binone/features/reports/report_builders.dart';
import 'package:binone/features/reports/report_doc.dart';
import 'package:binone/features/reports/report_pdf.dart';
import 'package:binone/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_file_sharer.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));
final _today = DateTime.utc(2026, 11, 12);

Client _client(String id, String name, {String? headId, String? remarks}) =>
    Client(
      id: id,
      name: name,
      mobile: '+91981234567${id.length}',
      dateOfBirth: DateTime.utc(1980, 1, 1),
      consentAt: DateTime.utc(2026),
      familyHeadId: headId,
      relation: headId == null ? null : FamilyRelation.spouse,
      remarks: remarks,
      clientClass: 'super',
    );

/// Every cell and fact of a report as one string, to search in.
String _text(ReportDoc doc) => [
  doc.title,
  ?doc.subtitle,
  for (final f in doc.facts) '${f.label} ${f.value}',
  for (final t in doc.tables) ...[
    ?t.title,
    ...t.headers,
    for (final row in t.rows) ...row,
    ...?t.totals,
  ],
].join('\n');

void main() {
  final ravi = _client('ravi', 'Ravi Test', remarks: 'PRIVATE NOTE');
  final asha = _client('asha', 'Asha Test', headId: 'ravi');
  final mohan = _client('mohan', 'Mohan Other');
  final policies = [
    samplePolicy(
      id: 'p1',
      clientId: 'ravi',
      policyNumber: '111',
      startDate: DateTime.utc(2016, 4, 1),
      policyTermYears: 15,
      sumAssuredPaise: 50000000,
      maturityGuaranteedPaise: 30000000,
      paidUpTo: DateTime.utc(2026, 4, 1),
      nominees: const [
        Nominee(
          name: 'Asha Test',
          sharePercent: 100,
          relation: FamilyRelation.spouse,
        ),
      ],
    ),
    samplePolicy(
      id: 'p2',
      clientId: 'asha',
      policyNumber: '222',
      sumAssuredPaise: 20000000,
    ),
    samplePolicy(id: 'p3', clientId: 'mohan', policyNumber: '333'),
  ];

  test('a client report shows only their policies and no agent notes', () {
    final doc = clientReport(
      _l10n,
      client: ravi,
      policies: policies,
      today: _today,
    );
    final text = _text(doc);
    expect(doc.forCustomer, isTrue);
    expect(text, contains('LIC · 111'));
    expect(text, isNot(contains('222')));
    expect(text, isNot(contains('333')));
    expect(text, isNot(contains('PRIVATE NOTE')));
    // Not even which code it was sold under.
    expect(text, isNot(contains('TEST123')));
    expect(text, contains('₹5,00,000')); // life cover
    expect(text, contains('Money-backs & maturity'));
    expect(text, contains('₹3,00,000')); // maturity
    expect(text, contains('Nominees'));
  });

  test('a family report covers every member, with their names', () {
    final family = familyOf(ravi, [ravi, asha, mohan])!;
    final doc = familyReport(
      _l10n,
      family: family,
      policies: policies,
      today: _today,
    );
    final rows = doc.tables.first.rows;
    expect(rows.map((r) => r.first), ['Ravi Test', 'Asha Test']);
    expect(_text(doc), isNot(contains('333')));
    expect(doc.title, 'Ravi Test family');
  });

  test('list reports are for the agent, with phone numbers', () {
    final dues = collectDues(policies, _today);
    final doc = dueListReport(
      _l10n,
      title: 'Due in 30 days',
      items: duesIn(dues, DueBucket.dueSoon),
      clients: [ravi, asha, mohan],
      today: _today,
    );
    expect(doc.forCustomer, isFalse);
    expect(doc.tables.single.headers, contains('Phone'));
  });

  test('the policies report follows the filter', () {
    final filtered = filterPolicies([
      ...policies,
      samplePolicy(id: 'h', insurerName: 'Niva Bupa', type: PolicyType.health),
    ], const PolicyFilter(insurerNames: {'Niva Bupa'}));
    expect(filtered.single.id, 'h');
  });

  test('PDF text: rupees become "Rs." and other scripts "?"', () {
    expect(pdfSafe('₹1,00,000 · ≈'), 'Rs. 1,00,000 · ~');
    expect(pdfSafe('रवि'), '???');
  });

  test('a 1,200-policy book still makes one PDF', () async {
    final many = [
      for (var i = 0; i < 1200; i++)
        samplePolicy(id: 'p$i', clientId: 'ravi', policyNumber: '$i'),
    ];
    final doc = policiesReport(
      _l10n,
      policies: many,
      clients: [ravi],
      today: _today,
      filterText: 'All policies',
    );
    final bytes = await buildReportPdf(
      doc,
      agentLines: const ['Test Agent', 'Test Insurance Services'],
      generated: _today,
      labels: (
        generatedOn: 'Made on',
        pageOf: (page, total) => 'Page $page of $total',
        customerNote: '',
      ),
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(50000));
  });

  testWidgets('Reports: one tap makes the lapsed list as a PDF', (
    tester,
  ) async {
    final sharer = FakeFileSharer();
    final today = todayInIndia();
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([
        // Unpaid for 60 days: lapsed.
        samplePolicy(
          startDate: addYears(today.subtract(const Duration(days: 60)), -3),
          paidUpTo: addYears(today.subtract(const Duration(days: 60)), -1),
        ),
      ]),
      profile: FakeProfileRepository(const AgentProfile(name: 'Test Agent')),
      sharer: sharer,
    );

    await tapOn(tester, find.byTooltip('Reports (PDF)'));
    expect(find.text('Test Agent'), findsOneWidget);
    await tapOn(tester, find.text('Lapsed'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    // The PDF opens first; nothing is sent until Send is tapped.
    expect(find.textContaining('PDF pages:'), findsOneWidget);
    expect(sharer.shared, isEmpty);
    await tapOn(tester, find.text('Send'));

    final file = sharer.shared.single;
    expect(file.fileName, startsWith('lapsed-'));
    expect(file.fileName, endsWith('.pdf'));
    expect(latin1.decode(file.bytes.sublist(0, 5)), '%PDF-');
  });

  testWidgets('the client page makes their report', (tester) async {
    final sharer = FakeFileSharer();
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([samplePolicy()]),
      sharer: sharer,
    );
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.byTooltip('Report (PDF)'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Send'));

    expect(sharer.shared.single.fileName, startsWith('Ravi-Test-policies-'));
  });

  testWidgets('a report can be saved on the phone', (tester) async {
    final saver = FakeFileSaver();
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([samplePolicy()]),
      saver: saver,
    );
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.byTooltip('Report (PDF)'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Save to phone'));

    expect(saver.saved.single, startsWith('Ravi-Test-policies-'));
    expect(find.text('PDF saved'), findsOneWidget);
  });
}
