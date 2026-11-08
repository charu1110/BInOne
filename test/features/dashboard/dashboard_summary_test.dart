import 'package:binone/features/dashboard/dashboard_summary.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  final today = DateTime.utc(2026, 11, 7);

  test('counts clients, policies, dues, lapsed and types', () {
    final summary = DashboardSummary.from(
      [sampleClient('c1', 'Asha Verma'), sampleClient('c2', 'Ravi Kumar')],
      [
        // Due in 5 days.
        samplePolicy(id: 'due', startDate: DateTime.utc(2026, 11, 12)),
        // In grace since 20 Oct.
        samplePolicy(id: 'grace', startDate: DateTime.utc(2026, 10, 20)),
        // Grace over.
        samplePolicy(id: 'lapsed', startDate: DateTime.utc(2026, 9, 1)),
        // Due next year: not counted.
        samplePolicy(
          id: 'later',
          type: PolicyType.health,
          kindId: 'individual',
          startDate: DateTime.utc(2027, 2, 1),
        ),
      ],
      today,
    );

    expect(summary.clientCount, 2);
    expect(summary.policyCount, 4);
    expect(summary.dueCount, 2);
    expect(summary.duePaise, 2 * samplePolicy().premiumPaise);
    expect(summary.lapsedCount, 1);
    expect(summary.countByType, {PolicyType.life: 3, PolicyType.health: 1});
    // Oldest unpaid first.
    expect(summary.upcoming.map((i) => i.policy.id), ['grace', 'due']);
  });

  test('upcoming is limited', () {
    final summary = DashboardSummary.from(const [], [
      for (var day = 8; day < 14; day++)
        samplePolicy(id: 'p$day', startDate: DateTime.utc(2026, 11, day)),
    ], today);
    expect(summary.dueCount, 6);
    expect(summary.upcoming, hasLength(3));
  });

  test('greeting follows the hour', () {
    expect(dayPartAt(6), DayPart.morning);
    expect(dayPartAt(11), DayPart.morning);
    expect(dayPartAt(12), DayPart.afternoon);
    expect(dayPartAt(16), DayPart.afternoon);
    expect(dayPartAt(17), DayPart.evening);
    expect(dayPartAt(23), DayPart.evening);
  });
}
