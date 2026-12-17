import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/blue_header.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/motor_rules.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';
import '../policies/domain/renewal_rules.dart';
import '../policies/presentation/premium_actions.dart';
import 'due_bucket_style.dart';
import '../../core/theme/app_icons.dart';

/// Loads policies and clients, then builds [ready] with today's dues.
class _DuesLoader extends ConsumerWidget {
  const _DuesLoader({required this.ready});

  final Widget Function(
    List<DueItem> items,
    Map<String?, Client> clientsById,
    DateTime today,
  )
  ready;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);
    if (policies.isLoading || clients.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (policies.hasError || clients.hasError) {
      return ErrorState(
        onRetry: () => ref
          ..invalidate(policiesProvider)
          ..invalidate(clientsProvider),
      );
    }
    final today = todayInIndia();
    return ready(collectDues(policies.requireValue, today), {
      for (final c in clients.requireValue) c.id: c,
    }, today);
  }
}

/// The Dues tab: one row per list. Each opens a page with only that list,
/// so the agent never sees everything mixed together.
class DuesScreen extends ConsumerWidget {
  const DuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        // Square bottom: the blue summary strip continues it.
        shape: const RoundedRectangleBorder(),
        title: Text(l10n.navDues),
      ),
      body: _DuesLoader(
        ready: (items, clientsById, today) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            BlueHeader(
              children: [
                BlueHeaderLine(
                  icon: AppIcons.paymentsOutlined,
                  text: duesSummary(l10n, items),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                l10n.listsHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DueListTiles(items: items),
            ),
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(
                        text: duesShareText(l10n, items, clientsById, today),
                      ),
                    ),
                    icon: const Icon(AppIcons.shareOutlined),
                    label: Text(l10n.duesShareAll),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "7 need attention · ₹1,78,740 to collect" — in grace plus due soon.
String duesSummary(AppLocalizations l10n, List<DueItem> items) {
  final open = [
    for (final item in items)
      if (item.bucket == DueBucket.inGrace || item.bucket == DueBucket.dueSoon)
        item,
  ];
  if (open.isEmpty) return l10n.duesSummaryNone;
  final paise = open.fold(0, (sum, item) => sum + item.policy.premiumPaise);
  return l10n.duesSummary(open.length, formatRupees(paise));
}

/// One big row per list: colour, name, what it means, how many — and for
/// money still collectable, how much.
class DueListTiles extends StatelessWidget {
  const DueListTiles({super.key, required this.items, this.extra = const []});

  final List<DueItem> items;

  /// More rows in the same style after the dues (e.g. follow-ups on Home).
  final List<ListRowCard> extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = <ListRowCard>[
      for (final bucket in DueBucket.values)
        if (duesIn(items, bucket) case final group)
          ListRowCard(
            color: bucket.color,
            icon: bucket.icon,
            title: bucket.label(l10n),
            subtitle: switch (bucket) {
              DueBucket.inGrace ||
              DueBucket.dueSoon when group.isNotEmpty => formatRupees(
                group.fold(0, (sum, i) => sum + i.policy.premiumPaise),
              ),
              _ => bucket.help(l10n),
            },
            count: group.length,
            onTap: () => context.push(AppRoutes.dueList(bucket)),
          ),
      ...extra,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );
  }
}

/// A coloured, tappable row with a big count — the "lists" on Home.
class ListRowCard extends StatelessWidget {
  const ListRowCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, color);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      // A light wash of the list's own colour, so lists are told apart.
      color: Color.alphaBlend(
        tone.color.withValues(alpha: AppSizes.listTint),
        theme.colorScheme.surface,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: tone.container,
                child: Icon(icon, size: 18, color: tone.onContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: count == 0 ? theme.disabledColor : tone.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Only one list, e.g. only lapsed policies.
class DueListScreen extends ConsumerWidget {
  const DueListScreen({super.key, required this.bucket});

  final DueBucket bucket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(bucket.label(l10n))),
      body: _DuesLoader(
        ready: (all, clientsById, today) {
          final items = duesIn(all, bucket);
          if (items.isEmpty) {
            return EmptyState(
              icon: AppIcons.celebrationOutlined,
              title: bucket.empty(l10n),
              message: bucket.help(l10n),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(child: Text(bucket.help(l10n))),
                  IconButton(
                    tooltip: l10n.duesShare,
                    icon: const Icon(AppIcons.shareOutlined),
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(
                        text: duesShareText(l10n, items, clientsById, today),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final item in items)
                DueCard(
                  item: item,
                  client: clientsById[item.policy.clientId],
                  today: today,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// One premium or renewal: a coloured edge, who and what, how much, when —
/// and buttons to remind on WhatsApp, mark it paid or renew.
class DueCard extends ConsumerWidget {
  const DueCard({
    super.key,
    required this.item,
    required this.client,
    required this.today,
  });

  final DueItem item;
  final Client? client;
  final DateTime today;

  String _when(AppLocalizations l10n) {
    final policy = item.policy;
    final state = item.state;
    final due = state.nextDue!;
    final days = due.difference(today).inDays;
    switch (item.bucket) {
      case DueBucket.inGrace:
        return '${l10n.duesWasDue(formatDate(due))} · '
            '${l10n.duesGraceLeft(state.graceDaysLeft(today)!)}';
      case DueBucket.dueSoon:
        final when = days == 0 ? l10n.agendaDueToday : l10n.duesInDays(days);
        return '$when · ${formatDate(due)}';
      case DueBucket.lapsed:
        return l10n.duesWasDue(formatDate(due));
      case DueBucket.expired:
        // A motor due date is the last day of cover; a health one is the
        // first day of the next term.
        final motor = policy.motor;
        final expired = policy.type == PolicyType.motor
            ? l10n.listExpiredOn(formatDate(due))
            : l10n.duesWasDue(formatDate(due));
        // No-claim bonus survives 90 days after expiry.
        if (policy.type == PolicyType.motor &&
            motor != null &&
            motor.ncbPercent != null &&
            motor.ncbPercent! > 0 &&
            !today.isAfter(ncbLastDay(due))) {
          return '$expired · '
              '${l10n.listNcbUntil(formatDate(ncbLastDay(due)), motor.ncbPercent!)}';
        }
        return expired;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final policy = item.policy;
    final tone = Tone.of(context, item.bucket.color);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.push(AppRoutes.policyDetails(policy.id!)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: tone.color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              client?.name ?? '—',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            formatRupees(policy.premiumPaise),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.policyTileTitle(
                          policy.insurerName,
                          policy.policyNumber,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _when(l10n),
                        style: TextStyle(
                          color: tone.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Wraps to a second line on narrow screens.
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (client != null)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.whatsapp,
                                side: const BorderSide(
                                  color: AppColors.whatsapp,
                                ),
                              ),
                              onPressed: () => sendPremiumReminder(
                                context,
                                client: client!,
                                policy: policy,
                                state: item.state,
                              ),
                              icon: const Icon(AppIcons.chatOutlined),
                              label: Text(l10n.remindWhatsApp),
                            ),
                          // Health/motor are renewed (even once expired);
                          // other premiums are marked paid.
                          if (usesRenewal(policy))
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                              ),
                              onPressed: () => context.push(
                                AppRoutes.policyRenew(policy.id!),
                              ),
                              icon: const Icon(AppIcons.autorenew),
                              label: Text(l10n.renew),
                            )
                          else if (item.bucket != DueBucket.lapsed)
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                              ),
                              onPressed: () =>
                                  markPremiumPaid(context, ref, policy),
                              icon: const Icon(AppIcons.check),
                              label: Text(l10n.markPaid),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A list as plain text for WhatsApp: one block per list, one line per
/// policy.
String duesShareText(
  AppLocalizations l10n,
  List<DueItem> items,
  Map<String?, Client> clientsById,
  DateTime today,
) {
  final lines = [l10n.duesShareTitle(formatDate(today))];
  for (final bucket in DueBucket.values) {
    final group = duesIn(items, bucket);
    if (group.isEmpty) continue;
    lines
      ..add('')
      ..add('*${bucket.label(l10n)}*');
    for (final item in group) {
      final policy = item.policy;
      lines.add(
        [
          '• ${clientsById[policy.clientId]?.name ?? '—'}',
          l10n.policyTileTitle(policy.insurerName, policy.policyNumber),
          formatRupees(policy.premiumPaise),
          formatDate(item.state.nextDue!),
        ].join(' · '),
      );
    }
  }
  return lines.join('\n');
}
