import 'package:binone/features/clients/domain/client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // Long lists only build what's on screen, so scroll down to find it.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
}

Future<void> _openClients(WidgetTester tester) async {
  await tester.tap(find.text('Clients'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('asks for a code before clients can be added', (tester) async {
    await pumpApp(tester);
    await _openClients(tester);

    expect(find.text('Add a code first'), findsOneWidget);
  });

  testWidgets('adds a client and opens their details', (tester) async {
    final app = await pumpApp(tester, codes: FakeCodesRepository([licCode]));
    await _openClients(tester);
    await _tap(tester, find.text('Add client'));

    await _enter(tester, 'Full name', 'Ravi Test');
    await _enter(tester, 'Mobile number', '98765 43210');
    await _enter(tester, 'Date of birth', '15081980');
    await _tap(tester, find.byType(CheckboxListTile));
    await _tap(tester, find.text('Save'));

    final saved = app.clients.clients.single;
    expect(saved.mobile, '+919876543210');
    expect(saved.dateOfBirth, DateTime.utc(1980, 8, 15));
    // The only code is ticked automatically.
    expect(saved.codeIds, ['code-lic']);

    // Now on the details screen.
    expect(find.text('Ravi Test'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('LIC · TEST123'), findsOneWidget);
  });

  testWidgets('shows what is missing before saving', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode, hdfcCode]),
    );
    await _openClients(tester);
    await _tap(tester, find.text('Add client'));
    await _enter(tester, 'Mobile number', '12345');
    await _enter(tester, 'Date of birth', '31022020');
    await _tap(tester, find.text('Save'));

    expect(find.text('Required'), findsOneWidget); // name
    expect(find.text('Enter a 10-digit mobile number'), findsOneWidget);
    expect(
      find.text('Enter a real date of birth as DD-MM-YYYY'),
      findsOneWidget,
    );
    expect(find.text('Choose at least one code'), findsOneWidget);
    expect(
      find.text("The client's consent is needed to save their details"),
      findsOneWidget,
    );
    expect(app.clients.clients, isEmpty);
  });

  testWidgets('search narrows the list', (tester) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('1', 'Ravi Test'),
        sampleClient('2', 'Mohan Sample'),
      ]),
    );
    await _openClients(tester);
    expect(find.text('Ravi Test'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'moh');
    await tester.pumpAndSettle();

    expect(find.text('Ravi Test'), findsNothing);
    expect(find.text('Mohan Sample'), findsOneWidget);
  });

  testWidgets('adds an existing client to a family', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('h', 'Ravi Test'),
        sampleClient('w', 'Asha Test'),
      ]),
    );
    await _openClients(tester);
    await _tap(tester, find.text('Ravi Test'));
    await _tap(tester, find.text('Add family member'));
    await _tap(tester, find.text('Asha Test'));
    await _tap(tester, find.text('Spouse (husband/wife)'));

    final wife = app.clients.byName('Asha Test');
    expect(wife.familyHeadId, 'h');
    expect(wife.relation, FamilyRelation.spouse);
    expect(find.text('Head of family'), findsOneWidget);
    expect(find.text('Spouse (husband/wife)'), findsOneWidget);
  });

  testWidgets('PAN and Aadhaar are only ever shown masked', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient(
          '1',
          'Ravi Test',
          pan: 'ABCDE1234F',
          aadhaar: '234567890123',
        ),
      ]),
    );
    await _openClients(tester);
    await _tap(tester, find.text('Ravi Test'));

    expect(find.text('XXXXXX234F'), findsOneWidget);
    expect(find.text('XXXX-XXXX-0123'), findsOneWidget);
    expect(find.text('ABCDE1234F'), findsNothing);

    await _tap(tester, find.byTooltip('Edit client'));
    expect(find.text('XXXXXX234F'), findsOneWidget);
    expect(find.text('ABCDE1234F'), findsNothing);
    expect(find.text('234567890123'), findsNothing);

    await _tap(tester, find.text('Save'));
    expect(app.clients.byName('Ravi Test').pan, 'ABCDE1234F');
  });

  testWidgets('a family head with members cannot be deleted', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('h', 'Ravi Test'),
        sampleClient('w', 'Asha Test', familyHeadId: 'h'),
      ]),
    );
    await _openClients(tester);
    await _tap(tester, find.text('Ravi Test'));
    await _tap(tester, find.byTooltip('Edit client'));
    await _tap(tester, find.byTooltip('Delete client'));

    expect(find.textContaining('is the head of a family'), findsOneWidget);
    expect(app.clients.clients, hasLength(2));
  });

  testWidgets('a code with clients under it cannot be deleted', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('1', 'Ravi Test')]),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('My codes'));
    await _tap(tester, find.text('Agent · TEST123'));
    await _tap(tester, find.byTooltip('Delete code'));

    expect(find.textContaining('1 client is under this code'), findsOneWidget);
    expect(app.codes.codes, hasLength(1));
  });
}
