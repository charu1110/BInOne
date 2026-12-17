import 'package:binone/core/utils/dates.dart';
import 'package:binone/core/utils/formatters.dart';
import 'package:binone/features/dues/dues_screen.dart';
import 'package:binone/features/followups/follow_up.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:binone/features/reminders/daily_summary.dart';
import 'package:binone/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_follow_ups_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

void main() {
  final today = DateTime.utc(2026, 11, 11);
  final l10n = lookupAppLocalizations(const Locale('en'));

  FollowUp followUp(String id, DateTime date, {bool done = false}) =>
      FollowUp(id: id, date: date, note: 'Call', clientId: 'c1', done: done);

  test('open follow-ups: overdue and the next week, not done ones', () {
    final open = openFollowUps([
      followUp('late', DateTime.utc(2026, 11, 1)),
      followUp('soon', DateTime.utc(2026, 11, 15)),
      followUp('far', DateTime.utc(2026, 12, 30)),
      followUp('done', DateTime.utc(2026, 11, 12), done: true),
    ], today);
    expect(open.map((f) => f.id), ['late', 'soon']);
  });

  test('a prospect follow-up survives saving and loading', () {
    final prospect = FollowUp(
      id: 'f1',
      date: today,
      note: 'Term plan quote',
      name: 'Meena Test',
      mobile: '+919876500010',
    );
    final loaded = FollowUp.fromMap('f1', prospect.toMap());
    expect(loaded.toMap(), prospect.toMap());
    expect(loaded.isProspect, isTrue);
  });

  test('the morning summary counts the day\'s work', () {
    final summary = dailySummary(
      day: today,
      policies: [
        // Due today.
        samplePolicy(id: 'a', startDate: today),
        // In grace (due 20 days ago).
        samplePolicy(
          id: 'b',
          startDate: today.subtract(const Duration(days: 20)),
        ),
        // Last day of grace.
        samplePolicy(
          id: 'c',
          startDate: today.subtract(const Duration(days: 30)),
        ),
      ],
      clients: [sampleClient('c1', 'Ravi Test')],
      followUps: [
        followUp('x', today),
        followUp('y', DateTime.utc(2026, 11, 20)),
      ],
    );
    expect(summary.dueToday, 1);
    expect(summary.inGrace, 1);
    expect(summary.lapsingToday, 1);
    expect(summary.followUps, 1);
    expect(
      summary.body(l10n),
      '1 premium due today · 1 lapses today · 1 in grace · 1 follow-up',
    );
  });

  test('the Dues list is shared as text, section by section', () {
    final items = collectDues([
      samplePolicy(id: 'p1', startDate: DateTime.utc(2026, 11, 13)),
    ], today);
    final text = duesShareText(l10n, items, {
      'c1': sampleClient('c1', 'Ravi Test'),
    }, today);
    expect(text, startsWith('Premium dues — 11-11-2026'));
    expect(text, contains('*Due in 30 days*'));
    expect(
      text,
      contains(
        '• Ravi Test · LIC · 123456789 · '
        '${formatRupees(2500000)} · 13-11-2026',
      ),
    );
  });

  testWidgets('adds a follow-up for a new person from Home, then ticks it', (
    tester,
  ) async {
    final followUps = FakeFollowUpsRepository();
    await pumpApp(
      tester,
      clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
      policies: FakePoliciesRepository(),
      followUps: followUps,
    );

    // The app-wide + button → Follow-up.
    await tapOn(tester, find.byTooltip('Add'));
    // Inside the + menu (Home has a Follow-up shortcut too).
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Follow-up'),
      ),
    );
    await tapOn(tester, find.text('New person'));
    await enterField(tester, 'Name', 'Meena Test');
    await enterField(tester, 'Mobile number', '9876500010');
    await enterField(tester, 'About', 'Term plan quote');
    await tapOn(tester, find.widgetWithText(ActionChip, 'Today'));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Save'),
      ),
    );

    final saved = followUps.followUps.single;
    expect(saved.name, 'Meena Test');
    expect(saved.mobile, '+919876500010');
    expect(saved.date, todayInIndia());
    // It's on Home's Today list.
    expect(find.text('Meena Test (new)'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Done'));
    expect(followUps.followUps.single.done, isTrue);
    expect(find.text('Meena Test (new)'), findsNothing);
  });
}
