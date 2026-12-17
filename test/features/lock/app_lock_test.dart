import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_unlocker.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/widget_actions.dart';

void main() {
  testWidgets('with app lock on, the app opens locked and unlocks', (
    tester,
  ) async {
    final unlocker = FakeUnlocker()..passes = false;
    await pumpApp(tester, appLockOn: true, unlocker: unlocker);

    // The phone's prompt is shown at once; failing it keeps the lock.
    expect(find.text('BInOne is locked'), findsOneWidget);
    expect(unlocker.prompts, 1);

    unlocker.passes = true;
    await tapOn(tester, find.text('Unlock'));
    expect(find.text('BInOne is locked'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a short trip away does not lock again', (tester) async {
    await pumpApp(tester, appLockOn: true);
    await tester.pumpAndSettle();
    expect(find.text('BInOne is locked'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('BInOne is locked'), findsNothing);
  });

  testWidgets('More → App lock needs a successful unlock to turn on', (
    tester,
  ) async {
    final unlocker = FakeUnlocker();
    await pumpApp(tester, unlocker: unlocker);
    await openTab(tester, 'More');

    await tapOn(tester, find.text('App lock'));

    expect(unlocker.prompts, 1);
    expect(find.text('App lock is on'), findsOneWidget);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);
  });

  testWidgets('no screen lock on the phone: explains instead', (tester) async {
    final unlocker = FakeUnlocker()..available = false;
    await pumpApp(tester, unlocker: unlocker);
    await openTab(tester, 'More');

    await tapOn(tester, find.text('App lock'));

    expect(find.textContaining('Set a screen lock'), findsOneWidget);
    expect(unlocker.prompts, 0);
  });
}
