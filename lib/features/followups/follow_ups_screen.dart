import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/contact_links.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/section_card.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import 'follow_up.dart';
import 'follow_ups_card.dart';
import 'follow_ups_repository.dart';
import '../../core/theme/app_icons.dart';

/// Every open follow-up on its own page: overdue, today, and coming up.
class FollowUpsScreen extends ConsumerWidget {
  const FollowUpsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final followUps = ref.watch(followUpsProvider);
    final clients = ref.watch(clientsProvider);

    Widget body;
    if (followUps.isLoading || clients.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (followUps.hasError || clients.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(followUpsProvider)
          ..invalidate(clientsProvider),
      );
    } else {
      final today = todayInIndia();
      final open = [
        for (final f in followUps.requireValue)
          if (!f.done) f,
      ]..sort((a, b) => a.date.compareTo(b.date));
      final byId = {for (final c in clients.requireValue) c.id: c};
      final groups = [
        (
          l10n.followUpsOverdue,
          AppColors.danger,
          [
            for (final f in open)
              if (f.date.isBefore(today)) f,
          ],
        ),
        (
          l10n.agendaToday,
          AppColors.warning,
          [
            for (final f in open)
              if (f.date == today) f,
          ],
        ),
        (
          l10n.followUpsLater,
          AppColors.info,
          [
            for (final f in open)
              if (f.date.isAfter(today)) f,
          ],
        ),
      ];
      body = open.isEmpty
          ? EmptyState(
              icon: AppIcons.phoneCallbackOutlined,
              title: l10n.followUpsEmptyTitle,
              message: l10n.followUpsNone,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final (title, color, items) in groups)
                  if (items.isNotEmpty)
                    SectionCard(
                      title: '$title · ${items.length}',
                      icon: AppIcons.phoneCallbackOutlined,
                      color: color,
                      child: Column(
                        children: [
                          for (final f in items)
                            FollowUpRow(
                              followUp: f,
                              client: byId[f.clientId],
                              today: today,
                            ),
                        ],
                      ),
                    ),
              ],
            );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.followUpsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editFollowUp(context, ref),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.followUpNew),
      ),
      body: body,
    );
  }
}

/// One follow-up: who, what, when — call, and mark done. Tap to edit.
class FollowUpRow extends ConsumerWidget {
  const FollowUpRow({
    super.key,
    required this.followUp,
    required this.client,
    required this.today,
  });

  final FollowUp followUp;
  final Client? client;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name =
        client?.name ??
        (followUp.name == null ? '—' : l10n.followUpProspect(followUp.name!));
    final mobile = client?.mobile ?? followUp.mobile;
    final days = followUp.date.difference(today).inDays;
    final when = days < 0
        ? l10n.followUpOverdue(formatDate(followUp.date))
        : days == 0
        ? l10n.agendaToday
        : '${l10n.duesInDays(days)} · ${formatDate(followUp.date)}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => editFollowUp(context, ref, initial: followUp),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${followUp.note}\n$when'),
      isThreeLine: true,
      trailing: FollowUpActions(followUp: followUp, mobile: mobile),
    );
  }
}

/// Call (when there's a number) and "done" for a follow-up.
class FollowUpActions extends ConsumerWidget {
  const FollowUpActions({super.key, required this.followUp, this.mobile});

  final FollowUp followUp;
  final String? mobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mobile case final number?)
          IconButton(
            tooltip: l10n.clientDetailsCall,
            icon: const Icon(AppIcons.call, color: AppColors.info),
            onPressed: () => launchUrl(
              callUri(number),
              mode: LaunchMode.externalApplication,
            ),
          ),
        IconButton.filledTonal(
          tooltip: l10n.followUpDone,
          icon: const Icon(AppIcons.check),
          onPressed: () async {
            final repository = await ref.read(
              followUpsRepositoryProvider.future,
            );
            await repository.save(followUp.copyWith(done: true));
          },
        ),
      ],
    );
  }
}
