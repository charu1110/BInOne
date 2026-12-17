import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fade_in.dart';
import '../../shared/widgets/section_card.dart';
import '../clients/data/clients_repository.dart';
import '../codes/data/codes_repository.dart';
import '../dues/dues_screen.dart';
import '../followups/follow_ups_card.dart';
import '../followups/follow_ups_repository.dart';
import '../followups/follow_ups_screen.dart';
import '../occasions/occasions_card.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/money_rules.dart';
import '../policies/domain/policy_status.dart';
import '../policies/domain/renewal_rules.dart';
import '../policies/presentation/premium_actions.dart';
import 'dashboard_summary.dart';
import 'today_checklist.dart';
import '../../core/theme/app_icons.dart';

/// Home: today's checklist, then one row per list (in grace, due in 30
/// days, lapsed, expired, follow-ups) — each opens a page with only that
/// list.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    final clients = ref.watch(clientsProvider);
    final policies = ref.watch(policiesProvider);
    final followUps = ref.watch(followUpsProvider);

    if (codes.isLoading || clients.isLoading || policies.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (codes.hasError || clients.hasError || policies.hasError) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: ErrorState(
          onRetry: () => ref
            ..invalidate(codesProvider)
            ..invalidate(clientsProvider)
            ..invalidate(policiesProvider),
        ),
      );
    }

    final today = todayInIndia();
    final allFollowUps = followUps.value ?? const [];
    final openFollowUps = allFollowUps.where((f) => !f.done).toList();
    final payoutsSoon = upcomingPayouts(
      policies.requireValue,
      today,
      until: today.add(const Duration(days: payoutsSoonDays)),
    );
    final overdueFollowUps = openFollowUps
        .where((f) => f.date.isBefore(today))
        .length;
    final todayItems = todayChecklist(
      policies: policies.requireValue,
      clients: clients.requireValue,
      followUps: allFollowUps,
      today: today,
    );
    final dues = collectDues(policies.requireValue, today);

    final sections = <Widget>[
      if (codes.requireValue.isEmpty) const _FirstCodeCard(),
      // With nothing today the "0 Today" tile already says so.
      if (todayItems.isNotEmpty) _TodayCard(items: todayItems, today: today),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Text(
          l10n.homeLists,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      DueListTiles(
        items: dues,
        extra: [
          ListRowCard(
            color: AppColors.success,
            icon: AppIcons.savingsOutlined,
            title: l10n.listPayouts,
            subtitle: payoutsSoon.isEmpty
                ? l10n.listPayoutsHelp
                : formatRupees(
                    payoutsSoon.fold(0, (s, p) => s + p.countedPaise),
                  ),
            count: payoutsSoon.length,
            onTap: () => context.push(AppRoutes.payouts),
          ),
          ListRowCard(
            color: AppColors.people,
            icon: AppIcons.phoneCallbackOutlined,
            title: l10n.followUpsTitle,
            subtitle: overdueFollowUps > 0
                ? l10n.followUpsOverdueCount(overdueFollowUps)
                : l10n.listFollowUpsHelp,
            count: openFollowUps.length,
            onTap: () => context.push(AppRoutes.followUps),
          ),
        ],
      ),
    ];

    // The blue header runs under the status bar, so its icons turn white.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            // A fixed blue strip behind the clock, so the list never
            // scrolls under the status bar.
            Container(
              height: MediaQuery.paddingOf(context).top,
              color: AppColors.brand,
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView(
                  // Room at the bottom so the + never covers the last row.
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    _HomeHeader(
                      today: today,
                      todayCount: todayItems.length,
                      inGraceCount: duesIn(dues, DueBucket.inGrace).length,
                    ),
                    for (final (i, section) in sections.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FadeIn(index: i, child: section),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The blue top of Home: the app's icon and name, a greeting with the date,
/// and today's two numbers on cards that overlap the blue.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.today,
    required this.todayCount,
    required this.inGraceCount,
  });

  final DateTime today;
  final int todayCount;
  final int inGraceCount;

  /// How far the count cards reach up into the blue.
  static const _overlap = 34.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final greeting = switch (dayPartAt(hourInIndia())) {
      DayPart.morning => l10n.dashboardGreetingMorning,
      DayPart.afternoon => l10n.dashboardGreetingAfternoon,
      DayPart.evening => l10n.dashboardGreetingEvening,
    };
    const onBrand = Colors.white;
    final onBrandSoft = Colors.white.withValues(alpha: 0.82);

    return Stack(
      children: [
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.paddingOf(context).top + 6,
                4,
                _overlap + 22,
              ),
              decoration: const BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/brand/app_icon.png',
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.appTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      // Any list or client as a PDF, whenever it's needed.
                      IconButton(
                        tooltip: l10n.reportsTitle,
                        color: onBrand,
                        icon: const Icon(AppIcons.pictureAsPdfOutlined),
                        onPressed: () => context.push(AppRoutes.reports),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    greeting,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: onBrand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('EEE, d MMM').format(today)} · '
                    '${l10n.homeNeedsYou(todayCount)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onBrandSoft,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: _overlap + 8),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 8,
          child: Row(
            children: [
              Expanded(
                child: _CountTile(
                  count: todayCount,
                  label: l10n.homeTileToday,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CountTile(
                  count: inGraceCount,
                  label: l10n.homeTileInGrace,
                  color: AppColors.graceAmber,
                  onTap: () =>
                      context.push(AppRoutes.dueList(DueBucket.inGrace)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One of the two numbers on Home's header, on a white card.
class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.count,
    required this.label,
    required this.color,
    this.onTap,
  });

  final int count;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: count == 0 ? theme.colorScheme.outline : color,
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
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
      icon: AppIcons.badgeOutlined,
      color: AppColors.motor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dashboardFirstCodeMessage),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => context.go(AppRoutes.codesAdd),
            icon: const Icon(AppIcons.add),
            label: Text(l10n.dashboardFirstCodeAction),
          ),
        ],
      ),
    );
  }
}

/// Only what happens today, one row each with the button that does it.
/// Shown only when there is something (the "Today" tile shows 0 otherwise).
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.items, required this.today});

  final List<TodayItem> items;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: '${l10n.agendaToday} · ${items.length}',
      icon: AppIcons.checklist,
      color: AppColors.danger,
      child: Column(
        children: [
          for (final item in items) _TodayRow(item: item, today: today),
        ],
      ),
    );
  }
}

extension on TodayKind {
  Color get color => switch (this) {
    TodayKind.lastDay => AppColors.danger,
    TodayKind.dueToday => AppColors.warning,
    TodayKind.maturity => AppColors.success,
    TodayKind.survivalBenefit => AppColors.money,
    TodayKind.followUp => AppColors.people,
    TodayKind.birthday || TodayKind.wedding => AppColors.family,
  };

  IconData get icon => switch (this) {
    TodayKind.lastDay => AppIcons.errorOutline,
    TodayKind.dueToday => AppIcons.event,
    TodayKind.maturity => AppIcons.emojiEventsOutlined,
    TodayKind.survivalBenefit => AppIcons.paymentsOutlined,
    TodayKind.followUp => AppIcons.phoneCallbackOutlined,
    TodayKind.birthday => AppIcons.cakeOutlined,
    TodayKind.wedding => AppIcons.favoriteOutline,
  };
}

class _TodayRow extends ConsumerWidget {
  const _TodayRow({required this.item, required this.today});

  final TodayItem item;
  final DateTime today;

  String _what(AppLocalizations l10n) {
    final policy = item.policy;
    final policyText = policy == null
        ? ''
        : l10n.policyTileTitle(policy.insurerName, policy.policyNumber);
    String money(int? paise) =>
        paise == null ? '' : ' · ${formatRupees(paise)}';
    final occasion = item.occasion;
    return switch (item.kind) {
      TodayKind.lastDay =>
        '${usesRenewal(policy!) ? l10n.todayExpiresTonight : l10n.todayLapsesTonight}'
            ' · $policyText${money(policy.premiumPaise)}',
      TodayKind.dueToday =>
        '${l10n.agendaDueToday} · $policyText${money(policy!.premiumPaise)}',
      TodayKind.maturity =>
        '${l10n.todayMaturity} · $policyText${money(item.amountPaise)}',
      TodayKind.survivalBenefit =>
        '${l10n.todaySurvivalBenefit}${money(item.amountPaise)} · $policyText',
      TodayKind.followUp => item.followUp!.note,
      TodayKind.birthday when occasion!.personName != null =>
        l10n.todayFamilyBirthday(occasion.years, occasion.client.name),
      TodayKind.birthday => l10n.agendaBirthday(occasion!.years),
      TodayKind.wedding => l10n.todayWedding(occasion!.years),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, item.kind.color);
    final followUp = item.followUp;
    final policy = item.policy;
    final name = switch (item.kind) {
      TodayKind.birthday || TodayKind.wedding => item.occasion!.name,
      TodayKind.followUp when item.client == null =>
        followUp!.name == null ? '—' : l10n.followUpProspect(followUp.name!),
      _ => item.client?.name ?? '—',
    };

    VoidCallback? open;
    Widget? action;
    switch (item.kind) {
      case TodayKind.lastDay || TodayKind.dueToday:
        open = () => context.push(AppRoutes.policyDetails(policy!.id!));
        action = usesRenewal(policy!)
            ? IconButton.filledTonal(
                tooltip: l10n.renew,
                icon: const Icon(AppIcons.autorenew),
                onPressed: () =>
                    context.push(AppRoutes.policyRenew(policy.id!)),
              )
            : IconButton.filledTonal(
                tooltip: l10n.markPaid,
                icon: const Icon(AppIcons.check),
                onPressed: () => markPremiumPaid(context, ref, policy),
              );
      case TodayKind.maturity || TodayKind.survivalBenefit:
        open = () => context.push(AppRoutes.policyDetails(policy!.id!));
      case TodayKind.followUp:
        open = () => editFollowUp(context, ref, initial: followUp);
        action = FollowUpActions(
          followUp: followUp!,
          mobile: item.client?.mobile ?? followUp.mobile,
        );
      case TodayKind.birthday || TodayKind.wedding:
        open = () => context.push(AppRoutes.clientDetails(item.client!.id!));
        action = IconButton.filledTonal(
          tooltip: l10n.occasionGreet,
          icon: const Icon(AppIcons.chat, color: AppColors.whatsapp),
          onPressed: () => sendGreeting(context, item.occasion!),
        );
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: open,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: tone.container,
        child: Icon(item.kind.icon, size: 18, color: tone.onContainer),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        _what(l10n),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: tone.color),
      ),
      trailing: action,
    );
  }
}
