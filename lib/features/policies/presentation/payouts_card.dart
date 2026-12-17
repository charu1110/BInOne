import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/data/clients_repository.dart';
import '../data/policies_repository.dart';
import '../domain/money_rules.dart';
import '../domain/policy.dart';
import 'money_card.dart';
import '../../../core/theme/app_icons.dart';

/// Money-backs and maturities still to come for [clientIds] (one client or
/// a whole family), grouped by year with each year's total.
class PayoutsCard extends ConsumerWidget {
  const PayoutsCard({super.key, required this.clientIds, required this.title});

  final Set<String> clientIds;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = todayInIndia();
    final policies = <Policy>[
      for (final p in ref.watch(policiesProvider).value ?? const <Policy>[])
        if (clientIds.contains(p.clientId)) p,
    ];
    final names = {
      for (final c in ref.watch(clientsProvider).value ?? const [])
        c.id: c.name,
    };
    final payouts = upcomingPayouts(policies, today);
    if (payouts.isEmpty) return const SizedBox.shrink();
    final total = payouts.fold(0, (sum, p) => sum + p.countedPaise);
    final years = {for (final p in payouts) p.date.year}.toList()..sort();

    return SectionCard(
      title: title,
      icon: AppIcons.savingsOutlined,
      color: AppColors.success,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.payoutsTotal(formatRupees(total)),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.success,
            ),
          ),
          for (final year in years) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$year',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  formatRupees(
                    payouts
                        .where((p) => p.date.year == year)
                        .fold(0, (sum, p) => sum + p.countedPaise),
                  ),
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            for (final payout in payouts.where((p) => p.date.year == year))
              PayoutRow(
                payout: payout,
                state: payout == payouts.first
                    ? PayoutState.next
                    : PayoutState.upcoming,
                title: clientIds.length > 1
                    ? '${names[payout.policy.clientId] ?? '—'} · '
                          '${l10n.policyTileTitle(payout.policy.insurerName, payout.policy.policyNumber)}'
                    : l10n.policyTileTitle(
                        payout.policy.insurerName,
                        payout.policy.policyNumber,
                      ),
                onTap: () =>
                    context.push(AppRoutes.policyDetails(payout.policy.id!)),
              ),
          ],
        ],
      ),
    );
  }
}
