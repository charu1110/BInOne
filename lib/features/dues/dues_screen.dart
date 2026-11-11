import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy_status.dart';
import '../policies/domain/renewal_rules.dart';
import '../policies/presentation/premium_actions.dart';
import 'due_bucket_style.dart';

/// Every premium that needs attention, most urgent first: overdue (in
/// grace), due today, this week, this month — and lapsed policies to revive.
class DuesScreen extends ConsumerWidget {
  const DuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);

    Widget body;
    String? shareText;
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
      final items = collectDues(policies.requireValue, today);
      final clientsById = {for (final c in clients.requireValue) c.id: c};
      if (items.isNotEmpty) {
        shareText = duesShareText(l10n, items, clientsById, today);
      }
      body = items.isEmpty
          ? EmptyState(
              icon: Icons.celebration_outlined,
              title: l10n.duesAllClearTitle,
              message: l10n.duesAllClearMessage,
            )
          : _DuesList(items: items, clientsById: clientsById, today: today);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navDues),
        actions: [
          // Send the list to WhatsApp (e.g. to an assistant) or keep it.
          if (shareText case final text?)
            IconButton(
              tooltip: l10n.duesShare,
              icon: const Icon(Icons.share_outlined),
              onPressed: () =>
                  SharePlus.instance.share(ShareParams(text: text)),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _DuesList extends StatelessWidget {
  const _DuesList({
    required this.items,
    required this.clientsById,
    required this.today,
  });

  final List<DueItem> items;
  final Map<String?, Client> clientsById;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    // Money still collectable: everything except lapsed policies.
    final toCollect = items
        .where((item) => item.bucket != DueBucket.lapsed)
        .fold(0, (sum, item) => sum + item.policy.premiumPaise);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _Summary(totalPaise: toCollect, items: items),
        for (final bucket in DueBucket.values)
          if (items.where((i) => i.bucket == bucket).toList() case final group
              when group.isNotEmpty) ...[
            _BucketHeader(bucket: bucket, count: group.length),
            for (final item in group)
              _DueCard(
                item: item,
                client: clientsById[item.policy.clientId],
                today: today,
              ),
          ],
      ],
    );
  }
}

/// "₹X to collect" with a coloured count per section.
class _Summary extends StatelessWidget {
  const _Summary({required this.totalPaise, required this.items});

  final int totalPaise;
  final List<DueItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, AppColors.brand);

    return Card(
      color: tone.container,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.duesToCollect, style: TextStyle(color: tone.onContainer)),
            Text(
              formatRupees(totalPaise),
              style: TextStyle(
                color: tone.onContainer,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final bucket in DueBucket.values)
                  if (items.where((i) => i.bucket == bucket).length
                      case final count when count > 0)
                    _CountChip(bucket: bucket, count: count),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.bucket, required this.count});

  final DueBucket bucket;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, bucket.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count  ${bucket.label(AppLocalizations.of(context))}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _BucketHeader extends StatelessWidget {
  const _BucketHeader({required this.bucket, required this.count});

  final DueBucket bucket;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, bucket.color);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Icon(bucket.icon, color: tone.color, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              bucket.label(AppLocalizations.of(context)),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: tone.color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 11,
            backgroundColor: tone.container,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                color: tone.onContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One premium to collect: a coloured edge for urgency, who and what, how
/// much, when — and buttons to remind on WhatsApp or mark it paid.
class _DueCard extends ConsumerWidget {
  const _DueCard({
    required this.item,
    required this.client,
    required this.today,
  });

  final DueItem item;
  final Client? client;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final policy = item.policy;
    final state = item.state;
    final due = state.nextDue!;
    final tone = Tone.of(context, item.bucket.color);

    final when = switch (item.bucket) {
      DueBucket.overdue =>
        '${l10n.duesWasDue(formatDate(due))} · '
            '${l10n.duesGraceLeft(state.graceDaysLeft(today)!)}',
      DueBucket.lapsed => l10n.duesWasDue(formatDate(due)),
      _ =>
        '${l10n.duesInDays(due.difference(today).inDays)} · '
            '${formatDate(due)}',
    };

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
                        when,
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
                                state: state,
                              ),
                              icon: const Icon(Icons.chat_outlined),
                              label: Text(l10n.remindWhatsApp),
                            ),
                          // Health/motor are renewed (even once lapsed);
                          // other premiums are marked paid.
                          if (usesRenewal(policy))
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                              ),
                              onPressed: () => context.push(
                                AppRoutes.policyRenew(policy.id!),
                              ),
                              icon: const Icon(Icons.autorenew),
                              label: Text(l10n.renew),
                            )
                          else if (item.bucket != DueBucket.lapsed)
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                              ),
                              onPressed: () =>
                                  markPremiumPaid(context, ref, policy),
                              icon: const Icon(Icons.check),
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

/// The Dues list as plain text for WhatsApp: one block per section, one
/// line per premium.
String duesShareText(
  AppLocalizations l10n,
  List<DueItem> items,
  Map<String?, Client> clientsById,
  DateTime today,
) {
  final lines = [l10n.duesShareTitle(formatDate(today))];
  for (final bucket in DueBucket.values) {
    final group = items.where((i) => i.bucket == bucket).toList();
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
