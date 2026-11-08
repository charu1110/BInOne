import 'package:binone/features/codes/domain/agency_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_codes_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> _openAddForm(WidgetTester tester) async {
  await tester.tap(find.text('Add your first code'));
  await tester.pumpAndSettle();
}

Future<void> _openCompanyPicker(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(InputDecorator, 'Company'));
  await tester.pumpAndSettle();
}

Future<void> _chooseCompany(WidgetTester tester, String name) async {
  await _openCompanyPicker(tester);
  await tester.enterText(find.byType(TextField).last, name);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, name).first);
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Save'));
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds a code from the home prompt', (tester) async {
    final repository = (await pumpApp(tester)).codes;

    await _openAddForm(tester);
    await _chooseCompany(tester, 'LIC');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code number'),
      '0123 456x',
    );
    await _tapSave(tester);

    expect(repository.codes.single.codeNumber, '0123456X');
    expect(repository.codes.single.insurerId, 'lic');
    // Back on the list, grouped under the company.
    expect(find.text('LIC'), findsOneWidget);
    expect(find.text('Agent · 0123456X'), findsOneWidget);
  });

  testWidgets('shows errors for missing company and number', (tester) async {
    final repository = (await pumpApp(tester)).codes;

    await _openAddForm(tester);
    await _tapSave(tester);

    expect(find.text('Choose a company'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(repository.codes, isEmpty);
  });

  testWidgets('blocks a duplicate code for the same company', (tester) async {
    final repository = (await pumpApp(
      tester,
      codes: FakeCodesRepository([
        const AgencyCode(
          id: 'c1',
          insurerId: 'lic',
          insurerName: 'LIC',
          type: CodeType.agent,
          codeNumber: '0123456X',
        ),
      ]),
    )).codes;

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My codes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add code'));
    await tester.pumpAndSettle();
    await _chooseCompany(tester, 'LIC');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code number'),
      '0123456x',
    );
    await _tapSave(tester);

    expect(find.text('You already have this code for LIC.'), findsOneWidget);
    expect(repository.codes, hasLength(1));
  });

  testWidgets('family member code needs a name', (tester) async {
    final repository = (await pumpApp(tester)).codes;

    await _openAddForm(tester);
    await _chooseCompany(tester, 'HDFC Life');
    await tester.tap(find.text('Partner'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code number'),
      'HDP1',
    );
    await tester.tap(find.text('Family member'));
    await tester.pumpAndSettle();
    await _tapSave(tester);

    expect(find.text('Required'), findsOneWidget);
    expect(repository.codes, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, "Family member's name"),
      'Sunita',
    );
    await _tapSave(tester);

    final saved = repository.codes.single;
    expect(saved.type, CodeType.partner);
    expect(saved.holder, CodeHolder.family);
    expect(saved.holderName, 'Sunita');
    expect(find.text('Code saved'), findsOneWidget);
  });

  testWidgets('a company not in the list can be typed in', (tester) async {
    final repository = (await pumpApp(tester)).codes;

    await _openAddForm(tester);
    await _openCompanyPicker(tester);
    await tester.enterText(find.byType(TextField).last, 'XYZ Brokers');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use "XYZ Brokers"'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code number'),
      'B77',
    );
    await _tapSave(tester);

    expect(repository.codes.single.insurerId, 'other');
    expect(repository.codes.single.insurerName, 'XYZ Brokers');
  });

  testWidgets('edits and deletes a code', (tester) async {
    final repository = (await pumpApp(
      tester,
      codes: FakeCodesRepository([
        const AgencyCode(
          id: 'c1',
          insurerId: 'lic',
          insurerName: 'LIC',
          type: CodeType.agent,
          codeNumber: 'A1',
        ),
      ]),
    )).codes;

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My codes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agent · A1'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code number'),
      'A2',
    );
    await _tapSave(tester);
    expect(repository.codes.single.codeNumber, 'A2');

    await tester.tap(find.text('Agent · A2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.codes, isEmpty);
    expect(find.text('No codes yet'), findsOneWidget);
  });
}
