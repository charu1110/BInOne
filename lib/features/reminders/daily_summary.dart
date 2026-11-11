import '../../l10n/app_localizations.dart';
import '../clients/domain/client.dart';
import '../followups/follow_up.dart';
import '../occasions/occasions.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';

/// What one morning's reminder says.
class DailySummary {
  const DailySummary({
    required this.day,
    required this.dueToday,
    required this.inGrace,
    required this.lapsingToday,
    required this.followUps,
    required this.occasions,
  });

  final DateTime day;
  final int dueToday;
  final int inGrace;

  /// Last day of grace — pay today or the policy lapses.
  final int lapsingToday;
  final int followUps;
  final int occasions;

  bool get isEmpty =>
      dueToday + inGrace + lapsingToday + followUps + occasions == 0;

  /// "2 premiums due today · 1 lapses today · 3 follow-ups · 1 birthday or
  /// anniversary".
  String body(AppLocalizations l10n) => [
    if (dueToday > 0) l10n.morningDue(dueToday),
    if (lapsingToday > 0) l10n.morningLapsing(lapsingToday),
    if (inGrace > 0) l10n.morningInGrace(inGrace),
    if (followUps > 0) l10n.morningFollowUps(followUps),
    if (occasions > 0) l10n.morningOccasions(occasions),
  ].join(' · ');
}

/// The summary for [day], from today's data (as if nothing changes until
/// then — the reminders are re-planned every time the app opens).
DailySummary dailySummary({
  required DateTime day,
  required List<Policy> policies,
  required List<Client> clients,
  required List<FollowUp> followUps,
}) {
  var dueToday = 0;
  var inGrace = 0;
  var lapsingToday = 0;
  for (final policy in policies) {
    final state = policyState(policy, day);
    if (state.status == LiveStatus.inForce && state.nextDue == day) {
      dueToday++;
    } else if (state.status == LiveStatus.inGrace) {
      state.graceEnd == day ? lapsingToday++ : inGrace++;
    }
  }
  return DailySummary(
    day: day,
    dueToday: dueToday,
    inGrace: inGrace,
    lapsingToday: lapsingToday,
    // Due that day, plus older ones still open.
    followUps: followUps.where((f) => !f.done && !f.date.isAfter(day)).length,
    occasions: upcomingOccasions(clients, policies, day, days: 0).length,
  );
}
