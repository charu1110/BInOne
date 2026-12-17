import '../../l10n/app_localizations.dart';
import '../clients/domain/client.dart';
import '../dashboard/today_checklist.dart';
import '../followups/follow_up.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';

/// What one morning's reminder says: the same things as Home's Today
/// checklist, counted.
class DailySummary {
  const DailySummary({
    required this.day,
    required this.dueToday,
    required this.inGrace,
    required this.lapsingToday,
    required this.followUps,
    required this.occasions,
    this.payouts = 0,
  });

  final DateTime day;
  final int dueToday;
  final int inGrace;

  /// Last day: unpaid tonight means it lapses or expires.
  final int lapsingToday;
  final int followUps;

  /// Birthdays and wedding anniversaries.
  final int occasions;

  /// Maturities and money-back payouts.
  final int payouts;

  bool get isEmpty =>
      dueToday + inGrace + lapsingToday + followUps + occasions + payouts == 0;

  /// "2 premiums due today · 1 lapses today · 3 follow-ups · 1 birthday or
  /// anniversary".
  String body(AppLocalizations l10n) => [
    if (dueToday > 0) l10n.morningDue(dueToday),
    if (lapsingToday > 0) l10n.morningLapsing(lapsingToday),
    if (inGrace > 0) l10n.morningInGrace(inGrace),
    if (payouts > 0) l10n.morningPayouts(payouts),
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
  final items = todayChecklist(
    policies: policies,
    clients: clients,
    followUps: followUps,
    today: day,
  );
  int count(Set<TodayKind> kinds) =>
      items.where((item) => kinds.contains(item.kind)).length;
  final lastDays = count({TodayKind.lastDay});
  return DailySummary(
    day: day,
    dueToday: count({TodayKind.dueToday}),
    // In grace, not counting those on their last day (said separately).
    inGrace:
        collectDues(
          policies,
          day,
        ).where((item) => item.bucket == DueBucket.inGrace).length -
        items
            .where(
              (item) =>
                  item.kind == TodayKind.lastDay &&
                  item.state?.status == LiveStatus.inGrace,
            )
            .length,
    lapsingToday: lastDays,
    followUps: count({TodayKind.followUp}),
    occasions: count({TodayKind.birthday, TodayKind.wedding}),
    payouts: count({TodayKind.maturity, TodayKind.survivalBenefit}),
  );
}
