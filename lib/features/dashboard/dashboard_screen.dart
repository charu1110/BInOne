import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/stat_tile.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../codes/data/codes_repository.dart';
import '../dues/due_bucket_style.dart';
import '../followups/follow_ups_card.dart';
import '../occasions/occasions_card.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';
import '../policies/presentation/policy_labels.dart';
import '../policies/presentation/status_style.dart';
import 'dashboard_summary.dart';

/// The agent's home: a greeting, the key numbers as coloured tiles, the next
/// premiums to collect and the mix of policy types.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    final clients = ref.watch(clientsProvider);
    final policies = ref.watch(policiesProvider);

    Widget body;
    if (codes.isLoading || clients.isLoading || policies.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (codes.hasError || clients.hasError || policies.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(codesProvider)
          ..invalidate(clientsProvider)
          ..invalidate(policiesProvider),
      );
    } else {
      final today = todayInIndia();
      body = _Dashboard(
        summary: DashboardSummary.from(
          clients.requireValue,
          policies.requireValue,
          today,
        ),
        clientsById: {for (final c in clients.requireValue) c.id: c},
        clients: clients.requireValue,
        policies: policies.requireValue,
        hasCodes: codes.requireValue.isNotEmpty,
        today: today,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: body,
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.summary,
    required this.clientsById,
    required this.clients,
    required this.policies,
    required this.hasCodes,
    required this.today,
  });

  final DashboardSummary summary;
  final Map<String?, Client> clientsById;
  final List<Client> clients;
  final List<Policy> policies;
  final bool hasCodes;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _Greeting(summary: summary, today: today),
        const SizedBox(height: 16),
        if (!hasCodes) ...[const _FirstCodeCard(), const SizedBox(height: 16)],
        _StatGrid(summary: summary),
        const SizedBox(height: 16),
        SectionCard(
          title: l10n.dashboardComingUp,
          icon: Icons.event_available,
          color: AppColors.warning,
          action: TextButton(
            onPressed: () => context.go(AppRoutes.dues),
            child: Text(l10n.dashboardSeeAll),
          ),
          child: summary.upcoming.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l10n.dashboardNothingDue),
                )
              : Column(
                  children: [
                    for (final item in summary.upcoming)
                      _UpcomingRow(
                        item: item,
                        client: clientsById[item.policy.clientId],
                        today: today,
                      ),
                  ],
                ),
        ),
        FollowUpsCard(clients: clients, today: today),
        OccasionsCard(clients: clients, policies: policies, today: today),
        SectionCard(
          title: l10n.dashboardBook,
          icon: Icons.donut_small_outlined,
          color: AppColors.life,
          child: summary.countByType.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l10n.dashboardBookEmpty),
                )
              : _TypeMix(countByType: summary.countByType),
        ),
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed: () => context.go(AppRoutes.clientsAdd),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(l10n.clientsAdd),
        ),
      ],
    );
  }
}

/// A gradient banner: "Good morning 👋", today's date and the money to
/// collect this month.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.summary, required this.today});

  final DashboardSummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final greeting = switch (dayPartAt(hourInIndia())) {
      DayPart.morning => l10n.dashboardGreetingMorning,
      DayPart.afternoon => l10n.dashboardGreetingAfternoon,
      DayPart.evening => l10n.dashboardGreetingEvening,
    };
    const white = TextStyle(color: Colors.white);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brand, AppColors.family],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: white.copyWith(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(
            DateFormat('EEEE, d MMMM').format(today),
            style: white.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.currency_rupee, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    summary.dueCount == 0
                        ? l10n.dashboardAllCollected
                        : l10n.dashboardToCollect(
                            formatRupees(summary.duePaise),
                          ),
                    style: white.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstCodeCard extends StatelessWidget {
  const _FirstCodeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.dashboardFirstCodeTitle,
      icon: Icons.badge_outlined,
      color: AppColors.motor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dashboardFirstCodeMessage),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => context.go(AppRoutes.codesAdd),
            icon: const Icon(Icons.add),
            label: Text(l10n.dashboardFirstCodeAction),
          ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      StatTile(
        icon: Icons.people,
        color: AppColors.people,
        value: '${summary.clientCount}',
        label: l10n.dashboardTileClients,
        onTap: () => context.go(AppRoutes.clients),
      ),
      StatTile(
        icon: Icons.description,
        color: AppColors.life,
        value: '${summary.policyCount}',
        label: l10n.dashboardTilePolicies,
        onTap: () => context.go(AppRoutes.policies),
      ),
      StatTile(
        icon: Icons.event,
        color: AppColors.warning,
        value: '${summary.dueCount}',
        label: l10n.dashboardTileDue,
        detail: summary.dueCount == 0 ? null : formatRupees(summary.duePaise),
        onTap: () => context.go(AppRoutes.dues),
      ),
      StatTile(
        icon: Icons.error_outline,
        color: AppColors.danger,
        value: '${summary.lapsedCount}',
        label: l10n.dashboardTileLapsed,
        onTap: () => context.go(AppRoutes.dues),
      ),
    ];

    // Two tiles per row; rows size to their content so large text fits.
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: 12),
                Expanded(child: tiles[i + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.client,
    required this.today,
  });

  final DueItem item;
  final Client? client;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, item.bucket.color);
    final due = item.state.nextDue!;
    final when = item.bucket == DueBucket.overdue
        ? l10n.duesWasDue(formatDate(due))
        : '${l10n.duesInDays(due.difference(today).inDays)} · '
              '${formatDate(due)}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.policyDetails(item.policy.id!)),
      leading: CircleAvatar(
        backgroundColor: tone.container,
        child: Icon(item.bucket.icon, color: tone.onContainer, size: 20),
      ),
      title: Text(
        client?.name ?? '—',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        when,
        style: TextStyle(color: tone.color, fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        formatRupees(item.policy.premiumPaise),
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    );
  }
}

/// A coloured bar split by policy type, with a count per type below it.
class _TypeMix extends StatelessWidget {
  const _TypeMix({required this.countByType});

  final Map<PolicyType, int> countByType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                for (final MapEntry(key: type, value: count)
                    in countByType.entries)
                  Expanded(
                    flex: count,
                    child: ColoredBox(
                      color: Tone.of(context, type.color).color,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: type, value: count) in countByType.entries)
              ToneBadge(
                label: '${type.label(l10n)} · $count',
                color: type.color,
                icon: type.icon,
              ),
          ],
        ),
      ],
    );
  }
}
