import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/contact_links.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/domain/client.dart';
import '../../clients/presentation/client_labels.dart';
import '../domain/health_details.dart';
import '../domain/health_rules.dart';
import '../domain/policy.dart';
import 'health_form.dart';
import '../../../core/theme/app_icons.dart';

/// The health parts of a policy page: total cover, who is covered, and when
/// each waiting period ends — what a client asks before a hospital visit.
List<Widget> healthDetailsCards(
  BuildContext context,
  Policy policy,
  List<Client> clients,
) {
  final health = policy.health;
  if (health == null) return const [];
  return [
    _CoverCard(policy: policy, health: health),
    _MembersCard(policy: policy, health: health, clients: clients),
    if (waitingMilestones(policy) case final milestones
        when milestones.isNotEmpty)
      _WaitingCard(policy: policy, health: health, milestones: milestones),
  ];
}

class _CoverCard extends StatelessWidget {
  const _CoverCard({required this.policy, required this.health});

  final Policy policy;
  final HealthDetails health;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tone = Tone.of(context, AppColors.health);
    final total = totalHealthCoverPaise(policy);
    final bonus = health.bonusPaise;
    final rows = [
      if (health.periodYears > 1)
        (l10n.healthPeriod, l10n.policyYears(health.periodYears)),
      if (health.deductiblePaise != null)
        (l10n.healthDeductible, formatRupees(health.deductiblePaise!)),
      if (health.coPayPercent != null)
        (l10n.healthCoPay, '${health.coPayPercent}%'),
      if (health.roomRentLimit != null)
        (l10n.healthRoomRent, health.roomRentLimit!),
      if (health.previousInsurer != null)
        (l10n.healthPreviousInsurer, health.previousInsurer!),
      if (health.tpaName != null) (l10n.healthTpa, health.tpaName!),
    ];
    final helpline = health.tpaHelpline;

    return SectionCard(
      title: l10n.healthTotalCover,
      icon: AppIcons.healthAndSafetyOutlined,
      color: AppColors.health,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            total == null ? '—' : formatRupees(total),
            style: TextStyle(
              color: tone.color,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (bonus != null && policy.sumAssuredPaise != null)
            Text(
              l10n.healthCoverBreakdown(
                formatRupees(policy.sumAssuredPaise!),
                formatRupees(bonus),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          // One tap to the cashless helpline, e.g. from the hospital desk.
          if (helpline != null) ...[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => launchUrl(
                callUri(helpline),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(AppIcons.supportAgent),
              label: Text(l10n.healthCallHelpline(helpline)),
            ),
          ],
        ],
      ),
    );
  }
}

class _MembersCard extends StatelessWidget {
  const _MembersCard({
    required this.policy,
    required this.health,
    required this.clients,
  });

  final Policy policy;
  final HealthDetails health;
  final List<Client> clients;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    // No list saved means only the proposer is covered.
    final members = health.members.isEmpty
        ? [HealthMember(person: InsuredPerson.client(policy.clientId))]
        : health.members;

    return SectionCard(
      title: l10n.healthMembersTitle,
      icon: AppIcons.groupsOutlined,
      color: AppColors.family,
      child: Column(
        children: [
          for (final member in members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: NameAvatar(
                name: healthMemberName(member, clients),
                radius: 18,
              ),
              title: Text(
                healthMemberName(member, clients),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  if (member.person.clientId == policy.clientId)
                    l10n.healthMemberProposer,
                  ?member.person.relation?.label(l10n),
                  if (healthMemberBirthDate(member, clients) case final dob?)
                    l10n.healthMemberAge(ageOn(dob, today)),
                  if (member.sumInsuredPaise != null)
                    formatRupees(member.sumInsuredPaise!),
                  if (member.conditions != null)
                    l10n.healthMemberHas(member.conditions!),
                  if (member.cardId != null)
                    l10n.healthCardShort(member.cardId!),
                ].join(' · '),
              ),
              trailing: member.person.clientId == null
                  ? null
                  : const Icon(AppIcons.chevronRight),
              onTap: member.person.clientId == null
                  ? null
                  : () => context.push(
                      AppRoutes.clientDetails(member.person.clientId!),
                    ),
            ),
        ],
      ),
    );
  }
}

/// A small timeline: ✓ for waiting periods that are over, ⏳ with the date
/// for those still running.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({
    required this.policy,
    required this.health,
    required this.milestones,
  });

  final Policy policy;
  final HealthDetails health;
  final List<WaitingMilestone> milestones;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = todayInIndia();
    final from = health.coveredSince ?? policy.startDate;

    String title(WaitingKind kind) => switch (kind) {
      WaitingKind.initial => l10n.healthWaitingInitial,
      WaitingKind.preExisting => l10n.healthWaitingPed,
      WaitingKind.specificDiseases => l10n.healthWaitingSpecific,
      WaitingKind.moratorium => l10n.healthWaitingMoratorium,
    };

    return SectionCard(
      title: l10n.healthWaitingTimeline,
      icon: AppIcons.hourglassBottom,
      color: AppColors.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final milestone in milestones)
            Builder(
              builder: (context) {
                final done = milestone.isReached(today);
                final tone = Tone.of(
                  context,
                  done ? AppColors.success : AppColors.warning,
                );
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: tone.container,
                    child: Icon(
                      done ? AppIcons.check : AppIcons.hourglassTop,
                      size: 18,
                      color: tone.onContainer,
                    ),
                  ),
                  title: Text(title(milestone.kind)),
                  subtitle: Text(
                    done
                        ? l10n.healthSince(formatDate(milestone.date))
                        : l10n.healthFrom(formatDate(milestone.date)),
                    style: TextStyle(
                      color: tone.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
          Text(
            l10n.healthWaitingNote(formatDate(from)),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
