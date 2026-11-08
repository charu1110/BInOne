import '../clients/domain/client.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';

/// The numbers on the Home screen, worked out from the agent's clients and
/// policies on [today].
class DashboardSummary {
  const DashboardSummary({
    required this.clientCount,
    required this.policyCount,
    required this.dueCount,
    required this.duePaise,
    required this.lapsedCount,
    required this.countByType,
    required this.upcoming,
  });

  factory DashboardSummary.from(
    List<Client> clients,
    List<Policy> policies,
    DateTime today, {
    int upcomingLimit = 3,
  }) {
    final dues = collectDues(policies, today);
    final collectable = [
      for (final item in dues)
        if (item.bucket != DueBucket.lapsed) item,
    ];
    return DashboardSummary(
      clientCount: clients.length,
      policyCount: policies.length,
      dueCount: collectable.length,
      duePaise: collectable.fold(0, (sum, i) => sum + i.policy.premiumPaise),
      lapsedCount: dues.length - collectable.length,
      countByType: {
        for (final type in PolicyType.values)
          if (policies.where((p) => p.type == type).length case final n
              when n > 0)
            type: n,
      },
      upcoming: collectable.take(upcomingLimit).toList(),
    );
  }

  final int clientCount;
  final int policyCount;

  /// Premiums in grace or due within 30 days, and their total.
  final int dueCount;
  final int duePaise;
  final int lapsedCount;

  /// Only types the agent has at least one policy of.
  final Map<PolicyType, int> countByType;

  /// The most urgent collectable dues, oldest first.
  final List<DueItem> upcoming;
}

enum DayPart { morning, afternoon, evening }

/// Which greeting fits an hour of the day (0–23).
DayPart dayPartAt(int hour) => hour < 12
    ? DayPart.morning
    : hour < 17
    ? DayPart.afternoon
    : DayPart.evening;
