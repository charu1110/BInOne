import 'package:binone/features/codes/domain/agency_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_codes_repository.dart';
import 'helpers/pump_app.dart';

void main() {
  testWidgets('home asks for a first code when there are none', (tester) async {
    await pumpApp(tester);

    expect(find.text('Start with your codes'), findsOneWidget);
    expect(find.text('Add your first code'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('home shows the welcome once a code exists', (tester) async {
    await pumpApp(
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
    );

    expect(find.text('Welcome to BInOne'), findsOneWidget);
  });

  testWidgets('bottom navigation switches between tabs', (tester) async {
    await pumpApp(tester);

    final tabs = {
      'Clients': 'Add a code first',
      'Policies': 'No policies yet',
      'Dues': 'Nothing due',
      'More': 'My codes',
      'Home': 'Start with your codes',
    };

    for (final MapEntry(key: tab, value: expected) in tabs.entries) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget, reason: 'on $tab tab');
    }
  });
}
