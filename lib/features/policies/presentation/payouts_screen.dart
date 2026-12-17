import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/data/clients_repository.dart';
import '../../clients/domain/client.dart';
import '../data/policies_repository.dart';
import '../domain/money_rules.dart';
import '../domain/policy_rules.dart';
import 'money_card.dart';
import 'premium_actions.dart';
import '../../../core/theme/app_icons.dart';

/// Home's "Money-backs & maturities" list: payouts in the next 30 days,
/// then the rest of the next 12 months — so the agent can call the client
/// before the money arrives.
class PayoutsScreen extends ConsumerWidget {
  const PayoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);

    Widget body;
    if (policies.isLoading || clients.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (policies.hasError || clients.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(policiesProvider)
          ..invalidate(clientsProvider),
      );
    } else {
      final today = todayInIndia();
      final soonEnd = today.add(const Duration(days: payoutsSoonDays));
      final all = upcomingPayouts(
        policies.requireValue,
        today,
        until: addYears(today, 1),
      );
      final byId = {for (final c in clients.requireValue) c.id: c};
      final groups = [
        (
          l10n.payoutsSoon,
          AppColors.success,
          [
            for (final p in all)
              if (!p.date.isAfter(soonEnd)) p,
          ],
        ),
        (
          l10n.payoutsThisYear,
          AppColors.money,
          [
            for (final p in all)
              if (p.date.isAfter(soonEnd)) p,
          ],
        ),
      ];
      body = all.isEmpty
          ? EmptyState(
              icon: AppIcons.savingsOutlined,
              title: l10n.payoutsEmptyTitle,
              message: l10n.payoutsHelp,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(l10n.payoutsHelp),
                const SizedBox(height: 8),
                for (final (title, color, items) in groups)
                  if (items.isNotEmpty)
                    SectionCard(
                      title:
                          '$title · ${formatRupees(items.fold(0, (s, p) => s + p.countedPaise))}',
                      icon: AppIcons.savingsOutlined,
                      color: color,
                      child: Column(
                        children: [
                          for (final payout in items)
                            _PayoutTile(
                              payout: payout,
                              client: byId[payout.policy.clientId],
                            ),
                        ],
                      ),
                    ),
              ],
            );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.listPayouts)),
      body: body,
    );
  }
}

class _PayoutTile extends StatelessWidget {
  const _PayoutTile({required this.payout, required this.client});

  final Payout payout;
  final Client? client;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final policy = payout.policy;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.policyDetails(policy.id!)),
      title: Text(
        client?.name ?? '—',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          '${formatDate(payout.date)} · '
              '${payout.kind == PayoutKind.maturity ? l10n.moneyMaturity : l10n.moneyMoneyBack} · '
              '${payoutAmountText(l10n, payout)}',
          l10n.policyTileTitle(policy.insurerName, policy.policyNumber),
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: client == null
          ? null
          : IconButton.filledTonal(
              tooltip: l10n.payoutsTellClient,
              icon: const Icon(AppIcons.chat, color: AppColors.whatsapp),
              onPressed: () => _tellClient(context, client!),
            ),
    );
  }

  Future<void> _tellClient(BuildContext context, Client client) async {
    final l10n = AppLocalizations.of(context);
    final language = await pickReminderLanguage(context);
    if (language == null || !context.mounted) return;
    final policy = payout.policy;
    final name = client.name.split(' ').first;
    final amount = payoutAmountText(l10n, payout);
    final date = formatDate(payout.date);
    final hindi = language == ReminderLanguage.hindi;
    final message = payout.kind == PayoutKind.maturity
        ? (hindi
              ? l10n.payoutMaturityHi(
                  name,
                  policy.insurerName,
                  policy.policyNumber,
                  amount,
                  date,
                )
              : l10n.payoutMaturityEn(
                  name,
                  policy.insurerName,
                  policy.policyNumber,
                  amount,
                  date,
                ))
        : (hindi
              ? l10n.payoutMoneyBackHi(
                  name,
                  policy.insurerName,
                  policy.policyNumber,
                  amount,
                  date,
                )
              : l10n.payoutMoneyBackEn(
                  name,
                  policy.insurerName,
                  policy.policyNumber,
                  amount,
                  date,
                ));
    await openWhatsAppMessage(context, client.mobile, message);
  }
}
