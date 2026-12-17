import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/scan/scan_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_scan.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';
import 'scan_samples.dart';

/// The life sample without the proposer's birth date, so the test client
/// (born on another day) still matches by name and mobile.
Map<String, dynamic> _ravisPolicy() {
  final fields = lifeScan();
  (fields['proposer'] as Map<String, dynamic>)['dateOfBirth'] = '';
  return fields;
}

Future<void> _scanAPdf(WidgetTester tester) async {
  await tapOn(tester, find.byTooltip('Add'));
  await tapOn(tester, find.text('Scan policy document'));
  await tapOn(tester, find.text('Choose PDF'));
  expect(find.text('PDF chosen'), findsOneWidget);
  await tapOn(tester, find.byType(CheckboxListTile));
  await tapOn(tester, find.text('Read document'));
}

void main() {
  testWidgets('scan → pick the client → filled form → save', (tester) async {
    final scan = FakeScanService(result: _ravisPolicy());
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('ravi', 'Ravi Test', mobile: '+919812345678'),
        sampleClient('asha', 'Asha Sample'),
      ]),
      scan: scan,
    );

    await _scanAPdf(tester);

    expect(scan.sent.single.mediaType, 'application/pdf');
    expect(find.text('What was read'), findsOneWidget);
    expect(find.text('Jeevan Sample'), findsOneWidget);
    expect(find.textContaining('slightly blurred'), findsOneWidget);
    // Only the matching client is suggested.
    expect(find.widgetWithText(ListTile, 'Asha Sample'), findsNothing);

    await tapOn(tester, find.widgetWithText(ListTile, 'Ravi Test'));

    expect(find.textContaining('Filled from the scan'), findsOneWidget);
    expect(find.text('987650001'), findsOneWidget);
    expect(find.text('25480.50'), findsOneWidget);

    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final saved = app.policies.policies.single;
    expect(saved.clientId, 'ravi');
    expect(saved.policyNumber, '987650001');
    expect(saved.premiumPaise, 2548050);
    expect(saved.startDate, DateTime.utc(2024, 3, 28));
    expect(saved.payType, PremiumPayType.limited);
    expect(saved.insured?.name, 'Aman Test');
    expect(saved.nominees, hasLength(3));
    expect(saved.source.codeId, 'code-lic');
  });

  testWidgets('missing fields stay empty and are listed', (tester) async {
    final fields = _ravisPolicy()
      ..['policyNumber'] = ''
      ..['premium'] = '';
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('ravi', 'Ravi Test', mobile: '+919812345678'),
      ]),
      scan: FakeScanService(result: fields),
    );

    await _scanAPdf(tester);
    await tapOn(tester, find.widgetWithText(ListTile, 'Ravi Test'));

    expect(
      find.text('Not found, please fill in: policy number, premium'),
      findsOneWidget,
    );
  });

  testWidgets('a new proposer is added as a client from the scan', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      scan: FakeScanService(result: lifeScan()),
    );

    await _scanAPdf(tester);
    await tapOn(tester, find.text('Add Shri Ravi Test as a new client'));

    // The client form starts with what was read.
    expect(find.text('Shri Ravi Test'), findsOneWidget);
    expect(find.text('9812345678'), findsOneWidget);
    expect(find.text('15-04-1980'), findsOneWidget);
    expect(app.clients.clients, isEmpty);
  });

  testWidgets('a failed read is explained and nothing opens', (tester) async {
    await pumpApp(
      tester,
      scan: FakeScanService(failure: ScanProblem.dailyLimit),
    );

    await _scanAPdf(tester);

    expect(find.textContaining("Today's scan limit"), findsOneWidget);
    // The error card pushes the button below the test screen's edge.
    await tester.scrollUntilVisible(
      find.text('Read document'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Read document'), findsOneWidget);
  });

  testWidgets('Read stays off until the client agrees', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Add'));
    await tapOn(tester, find.text('Scan policy document'));
    await tapOn(tester, find.text('Choose PDF'));

    final read = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Read document'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(read.onPressed, isNull);
  });
}
