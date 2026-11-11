import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../clients/data/clients_repository.dart';
import '../followups/follow_ups_repository.dart';
import '../policies/data/policies_repository.dart';
import 'daily_summary.dart';
import 'reminder_scheduler.dart';

/// How many mornings ahead are planned. Opening the app re-plans them, so
/// an agent who uses the app weekly never runs out.
const morningRemindersAhead = 7;

/// Wraps the app's tabs and keeps the morning reminders in step with the
/// data: whenever dues, follow-ups or clients change, the next mornings are
/// planned again.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  /// What was planned last, so unchanged data isn't re-planned.
  String? _planned;

  void _plan(List<MorningReminder> reminders) {
    final signature = [for (final r in reminders) '${r.day}|${r.body}']
        .join(';');
    if (signature == _planned) return;
    _planned = signature;
    // Failing to plan a reminder must never stop the app.
    ref.read(reminderSchedulerProvider).replaceAll(reminders).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final policies = ref.watch(policiesProvider).value;
    final clients = ref.watch(clientsProvider).value;
    final followUps = ref.watch(followUpsProvider).value;
    if (policies != null && clients != null && followUps != null) {
      final l10n = AppLocalizations.of(context);
      final today = todayInIndia();
      final reminders = [
        for (var i = 0; i < morningRemindersAhead; i++)
          if (dailySummary(
                day: today.add(Duration(days: i)),
                policies: policies,
                clients: clients,
                followUps: followUps,
              )
              case final summary when !summary.isEmpty)
            MorningReminder(
              day: summary.day,
              title: l10n.morningTitle,
              body: summary.body(l10n),
            ),
      ];
      WidgetsBinding.instance.addPostFrameCallback((_) => _plan(reminders));
    }
    return widget.child;
  }
}
