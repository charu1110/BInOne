import 'package:binone/features/clients/domain/client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

void main() {
  testWidgets('adds a client and opens their details', (tester) async {
    // No codes needed: codes are chosen per policy, not per client.
    final app = await pumpApp(tester);
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Add client'));

    await enterField(tester, 'Full name', 'Ravi Test');
    await enterField(tester, 'Mobile number', '98765 43210');
    await enterField(tester, 'Date of birth', '15081980');
    await tapOn(tester, find.text('Male'));
    await tapOn(tester, find.text('Super'));
    await enterField(
      tester,
      'Remarks (only you can see these)',
      'Call after 6 pm',
    );
    await tapOn(tester, find.byType(CheckboxListTile));
    await tapOn(tester, find.text('Save'));

    final saved = app.clients.clients.single;
    expect(saved.mobile, '+919876543210');
    expect(saved.dateOfBirth, DateTime.utc(1980, 8, 15));
    expect(saved.gender, Gender.male);
    expect(saved.clientClass, 'super');
    expect(find.text('Ravi Test added to your clients'), findsOneWidget);

    // Now on the details screen, with the briefing at the top.
    expect(find.text('Call after 6 pm'), findsOneWidget);
    // Phone and class share one line on the blue header.
    expect(find.textContaining('Class Super'), findsOneWidget);
    expect(find.text('Ravi Test'), findsWidgets);
    expect(find.textContaining('+91 98765 43210'), findsOneWidget);
  });

  testWidgets('shows what is missing before saving', (tester) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode, hdfcCode]),
    );
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Add client'));
    await enterField(tester, 'Mobile number', '12345');
    await enterField(tester, 'Date of birth', '31022020');
    await tapOn(tester, find.text('Save'));

    expect(find.text('Required'), findsOneWidget); // name
    expect(find.text('Enter a 10-digit mobile number'), findsOneWidget);
    expect(
      find.text('Enter a real date of birth as DD-MM-YYYY'),
      findsOneWidget,
    );
    expect(find.text('Choose a gender'), findsOneWidget);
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
    await openTab(tester, 'Clients');
    expect(find.text('Ravi Test'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'moh');
    await tester.pumpAndSettle();

    expect(find.text('Ravi Test'), findsNothing);
    expect(find.text('Mohan Sample'), findsOneWidget);
  });

  testWidgets('class filter shows only that class', (tester) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([
        sampleClient('1', 'Ravi Test', clientClass: 'super'),
        sampleClient('2', 'Mohan Sample', clientClass: 'b'),
      ]),
    );
    await openTab(tester, 'Clients');

    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Super'));

    expect(find.text('Ravi Test'), findsOneWidget);
    expect(find.text('Mohan Sample'), findsNothing);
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
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.text('Family'));
    await tapOn(tester, find.text('Add family member'));
    await tapOn(tester, find.text('Asha Test'));
    await tapOn(tester, find.text('Spouse (husband/wife)'));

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
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    // PAN and Aadhaar are on the Details tab.
    await tapOn(tester, find.text('Details'));

    expect(find.text('XXXXXX234F'), findsOneWidget);
    expect(find.text('XXXX-XXXX-0123'), findsOneWidget);
    expect(find.text('ABCDE1234F'), findsNothing);

    await tapOn(tester, find.byTooltip('Edit client'));
    await scrollTo(tester, find.text('XXXXXX234F'));
    expect(find.text('XXXXXX234F'), findsOneWidget);
    expect(find.text('ABCDE1234F'), findsNothing);
    expect(find.text('234567890123'), findsNothing);

    await tapOn(tester, find.text('Save'));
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
    await openTab(tester, 'Clients');
    await tapOn(tester, find.text('Ravi Test'));
    await tapOn(tester, find.byTooltip('Edit client'));
    await tapOn(tester, find.byTooltip('Delete client'));

    expect(find.textContaining('is the head of a family'), findsOneWidget);
    expect(app.clients.clients, hasLength(2));
  });

  testWidgets('a code with policies sold under it cannot be deleted', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository([samplePolicy(clientId: 'c1')]),
    );
    await openTab(tester, 'More');
    await tapOn(tester, find.text('My codes'));
    await tapOn(tester, find.text('Agent · TEST123'));
    await tapOn(tester, find.byTooltip('Delete code'));

    expect(
      find.textContaining('1 policy is sold under this code'),
      findsOneWidget,
    );
    expect(app.codes.codes, hasLength(1));
  });
}
