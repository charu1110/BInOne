import 'package:binone/core/utils/dates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_clients_repository.dart';
import 'helpers/fake_codes_repository.dart';
import 'helpers/fake_policies_repository.dart';
import 'helpers/pump_app.dart';
import 'helpers/sample_data.dart';
import 'helpers/widget_actions.dart';

void main() {
  testWidgets('home asks for a first code when there are none', (tester) async {
    await pumpApp(tester);

    expect(find.text('Start with your codes'), findsOneWidget);
    expect(find.text('Add your first code'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('home shows the key numbers once a code exists', (tester) async {
    await pumpApp(
      tester,
      codes: FakeCodesRepository([licCode]),
      clients: FakeClientsRepository([sampleClient('c1', 'Asha Verma')]),
      policies: FakePoliciesRepository([
        samplePolicy(startDate: todayInIndia().add(const Duration(days: 3))),
      ]),
    );

    expect(find.text('Start with your codes'), findsNothing);
    expect(find.text('Clients'), findsWidgets);
    expect(find.text('Due in 30 days'), findsOneWidget);
    // The due premium is listed under "Coming up".
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.text('Life · 1'), findsOneWidget);
  });

  testWidgets('bottom navigation switches between tabs', (tester) async {
    await pumpApp(tester);

    final tabs = {
      'Clients': 'No clients yet',
      'Policies': 'No policies yet',
      'Dues': 'All clear! 🎉',
      'More': 'My codes',
      'Home': 'Start with your codes',
    };

    for (final MapEntry(key: tab, value: expected) in tabs.entries) {
      await openTab(tester, tab);
      expect(find.text(expected), findsOneWidget, reason: 'on $tab tab');
    }
  });
}
