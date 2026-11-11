import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/data/clients_repository.dart';
import '../../clients/domain/client.dart';
import '../../clients/presentation/client_labels.dart';
import '../../codes/data/codes_repository.dart';
import '../data/policies_repository.dart';
import '../domain/policy.dart';
import '../domain/policy_rules.dart';
import '../domain/policy_status.dart';
import '../domain/policy_type_fields.dart';
import '../domain/premium_payment.dart';
import '../domain/renewal_rules.dart';
import '../domain/revival_rules.dart';
import 'claims_section.dart';
import 'health_details_cards.dart';
import 'health_form.dart';
import 'motor_details_cards.dart';
import 'policy_labels.dart';
import 'premium_actions.dart';
import 'status_style.dart';

class PolicyDetailsScreen extends ConsumerWidget {
  const PolicyDetailsScreen({super.key, required this.policyId});

  final String policyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);

    return policies.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(onRetry: () => ref.invalidate(policiesProvider)),
      ),
      data: (all) {
        final policy = all.where((p) => p.id == policyId).firstOrNull;
        if (policy == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.policyNotFound)),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(policy.policyNumber),
            actions: [
              IconButton(
                tooltip: l10n.policyDetailsEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(AppRoutes.policyEdit(policyId)),
              ),
            ],
          ),
          body: _PolicyDetails(policy: policy),
        );
      },
    );
  }
}

/// One label/value line inside a section; with [onTap] it's a link.
typedef _Row = (String label, String value, VoidCallback? onTap);

class _PolicyDetails extends ConsumerWidget {
  const _PolicyDetails({required this.policy});

  final Policy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider).value ?? const <Client>[];
    final codes = ref.watch(codesProvider).value ?? const [];
    final payments = <PremiumPayment>[
      for (final payment
          in ref.watch(paymentsProvider).value ?? const <PremiumPayment>[])
        if (payment.policyId == policy.id) payment,
    ]..sort((a, b) => b.dueDate.compareTo(a.dueDate));
    Client? clientById(String? id) =>
        clients.where((c) => c.id == id).firstOrNull;

    final proposer = clientById(policy.clientId);
    final insured = policy.insured;
    final insuredClient = clientById(insured?.clientId);
    final mode = policy.paymentMode;
    final payingYears = premiumPayingYears(policy);
    final state = policyState(policy, todayInIndia());
    final maturesOn = maturityDate(policy);
    final fields = fieldsFor(policy.type, policy.kindId);

    String years(int count) => l10n.policyYears(count);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _Header(policy: policy),
        const SizedBox(height: 12),
        _StatusBanner(policy: policy, state: state, client: proposer),
        const SizedBox(height: 12),
        _Section(
          title: l10n.policyDetailsPeople,
          icon: Icons.people_outline,
          color: AppColors.people,
          rows: [
            (
              l10n.policyDetailsProposer,
              proposer?.name ?? '—',
              proposer == null
                  ? null
                  : () => context.push(AppRoutes.clientDetails(proposer.id!)),
            ),
            // Health policies show their members in their own card.
            if (policy.health == null && policy.motor == null)
              (
                l10n.policyDetailsInsured,
                switch (insured) {
                  null => l10n.policyFormInsuredSame,
                  _ when insuredClient != null => insuredClient.name,
                  InsuredPerson(:final name, :final relation) => [
                    name ?? '—',
                    ?relation?.label(l10n),
                  ].join(' · '),
                },
                insuredClient == null
                    ? null
                    : () => context.push(
                        AppRoutes.clientDetails(insuredClient.id!),
                      ),
              ),
            (l10n.policyFormSource, policy.source.label(l10n, codes), null),
          ],
        ),
        _Section(
          title: l10n.policyDetailsPayment,
          icon: Icons.currency_rupee,
          color: AppColors.money,
          rows: [
            if (policy.planName != null)
              (l10n.policyDetailsPlan, policy.planName!, null),
            if (policy.planUin != null)
              (l10n.policyFormUin, policy.planUin!, null),
            (
              l10n.policyDetailsPremium,
              mode == null
                  ? formatRupees(policy.premiumPaise)
                  : l10n.policyPremiumEvery(
                      formatRupees(policy.premiumPaise),
                      mode.label(l10n),
                    ),
              null,
            ),
            (
              l10n.policyFormPayType,
              [
                policy.payType.label(l10n),
                if (policy.payType == PremiumPayType.limited &&
                    payingYears != null)
                  years(payingYears),
              ].join(' · '),
              null,
            ),
            (l10n.policyDetailsStart, formatDate(policy.startDate), null),
            if (policy.policyTermYears != null)
              (l10n.policyDetailsTerm, years(policy.policyTermYears!), null),
            if (policy.sumAssuredPaise != null)
              (
                fields.cover == CoverKind.sumInsured
                    ? l10n.policyDetailsSumInsured
                    : l10n.policyDetailsSumAssured,
                formatRupees(policy.sumAssuredPaise!),
                null,
              ),
          ],
        ),
        ...healthDetailsCards(context, policy, clients),
        ...motorDetailsCards(context, policy),
        if (_benefitRows(l10n, maturesOn, fields) case final rows
            when rows.isNotEmpty)
          _Section(
            title: l10n.policyDetailsBenefits,
            icon: Icons.savings_outlined,
            color: AppColors.success,
            rows: rows,
          ),
        if (policy.nominees.isNotEmpty)
          _Section(
            title: l10n.policyFormNominees,
            icon: Icons.family_restroom,
            color: AppColors.family,
            rows: [
              for (final nominee in policy.nominees)
                (
                  nominee.name,
                  [
                    ?nominee.relation?.label(l10n),
                    l10n.nomineeSummary(nominee.sharePercent),
                    if (nominee.appointeeName != null)
                      l10n.nomineeAppointeeSummary(nominee.appointeeName!),
                  ].join(' · '),
                  null,
                ),
            ],
          ),
        if (policy.riders.isNotEmpty)
          _Section(
            title: l10n.policyFormRiders,
            icon: Icons.add_moderator_outlined,
            color: AppColors.life,
            rows: [
              for (final rider in policy.riders)
                (
                  rider.name,
                  [
                    if (rider.coverPaise != null)
                      formatRupees(rider.coverPaise!),
                    if (rider.premiumPaise != null)
                      formatRupees(rider.premiumPaise!),
                  ].join(' · '),
                  null,
                ),
            ],
          ),
        if (policy.bonusAccruedPaise != null ||
            policy.loanPaise != null ||
            policy.surrenderValuePaise != null)
          _Section(
            title: l10n.policyFormCurrentValues,
            icon: Icons.receipt_long_outlined,
            color: AppColors.info,
            rows: [
              if (policy.valuesAsOn != null)
                (
                  l10n.policyDetailsValuesAsOn,
                  formatDate(policy.valuesAsOn!),
                  null,
                ),
              if (policy.bonusAccruedPaise != null)
                (
                  l10n.policyFormBonus,
                  formatRupees(policy.bonusAccruedPaise!),
                  null,
                ),
              if (policy.loanPaise != null)
                (l10n.policyFormLoan, formatRupees(policy.loanPaise!), null),
              if (policy.surrenderValuePaise != null)
                (
                  l10n.policyFormSurrenderValue,
                  formatRupees(policy.surrenderValuePaise!),
                  null,
                ),
            ],
          ),
        if (policy.paymentMode != null)
          _PaymentsSection(policy: policy, payments: payments),
        if (policy.history.isNotEmpty)
          PolicyHistoryCard(history: policy.history),
        ClaimsSection(
          policy: policy,
          memberNames: [
            for (final member in policy.health?.members ?? const [])
              healthMemberName(member, clients),
          ],
        ),
        if (policy.note != null)
          _Section(
            title: l10n.policyFormNote,
            icon: Icons.sticky_note_2_outlined,
            color: AppColors.neutral,
            rows: [(policy.note!, '', null)],
          ),
      ],
    );
  }

  List<_Row> _benefitRows(
    AppLocalizations l10n,
    DateTime? maturesOn,
    PolicyTypeFields fields,
  ) {
    return [
      if (maturesOn != null && fields.maturity)
        (l10n.policyDetailsMaturityDate, formatDate(maturesOn), null),
      if (policy.maturityGuaranteedPaise != null)
        (
          l10n.policyDetailsMaturityGuaranteed,
          formatRupees(policy.maturityGuaranteedPaise!),
          null,
        ),
      if (policy.maturityAt4Paise != null)
        (
          l10n.policyDetailsMaturityAt4,
          formatRupees(policy.maturityAt4Paise!),
          null,
        ),
      if (policy.maturityAt8Paise != null)
        (
          l10n.policyDetailsMaturityAt8,
          formatRupees(policy.maturityAt8Paise!),
          null,
        ),
      if (policy.pensionAmountPaise != null)
        (
          l10n.policyDetailsPension,
          [
            formatRupees(policy.pensionAmountPaise!),
            ?policy.pensionFrequency?.label(l10n),
          ].join(' · '),
          null,
        ),
      if (policy.pensionStartDate != null)
        (
          l10n.policyDetailsPensionStart,
          formatDate(policy.pensionStartDate!),
          null,
        ),
      for (final benefit in policy.survivalBenefits)
        (
          l10n.policyDetailsPayoutOn(formatDate(benefit.date)),
          formatRupees(benefit.amountPaise),
          null,
        ),
    ];
  }
}

/// Company, plan kind and type, in the type's colour.
class _Header extends StatelessWidget {
  const _Header({required this.policy});

  final Policy policy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, policy.type.color);
    final theme = Theme.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: tone.container,
          child: Icon(policy.type.icon, color: tone.onContainer, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                policy.insurerName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              ToneBadge(
                label: policy.kindLabel(l10n),
                color: policy.type.color,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The big coloured card at the top: where the policy stands and what to
/// do next (mark the premium paid, or remind the client on WhatsApp).
class _StatusBanner extends ConsumerWidget {
  const _StatusBanner({
    required this.policy,
    required this.state,
    required this.client,
  });

  final Policy policy;
  final PolicyState state;
  final Client? client;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = state.status;
    final tone = Tone.of(context, status.color);
    final due = state.nextDue;
    final today = todayInIndia();

    final message = switch (status) {
      LiveStatus.inForce when due != null => l10n.bannerNextDue(
        formatDate(due),
      ),
      LiveStatus.inForce => l10n.bannerNothingDue,
      LiveStatus.inGrace => l10n.bannerInGrace(
        formatDate(due!),
        state.graceDaysLeft(today)!,
      ),
      LiveStatus.lapsed => l10n.bannerLapsed(
        formatDate(due!),
        formatDate(state.graceEnd!),
      ),
      LiveStatus.matured => l10n.bannerMatured,
      _ => l10n.bannerClosed,
    };
    final canAct = due != null;

    return Card(
      color: tone.container,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(status.icon, color: tone.onContainer, size: 28),
                const SizedBox(width: 12),
                Text(
                  status.label(l10n),
                  style: TextStyle(
                    color: tone.onContainer,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(message, style: TextStyle(color: tone.onContainer)),
            if (usualRevivalDeadline(policy, today) case final deadline?) ...[
              const SizedBox(height: 4),
              Text(
                l10n.bannerRevivable(formatDate(deadline)),
                style: TextStyle(
                  color: tone.onContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (canAct) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: tone.color,
                      ),
                      // Health/motor are bought again each term: Renew.
                      onPressed: usesRenewal(policy)
                          ? () =>
                                context.push(AppRoutes.policyRenew(policy.id!))
                          : () => markPremiumPaid(context, ref, policy),
                      icon: Icon(
                        usesRenewal(policy)
                            ? Icons.autorenew
                            : Icons.check_circle_outline,
                      ),
                      label: Text(
                        usesRenewal(policy) ? l10n.renew : l10n.markPaid,
                      ),
                    ),
                  ),
                  if (client != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: tone.onContainer,
                          side: BorderSide(color: tone.onContainer),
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
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A coloured section of label/value rows.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.color,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      icon: icon,
      color: color,
      child: Column(
        children: [
          for (final (label, value, onTap) in rows)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              subtitle: value.isEmpty
                  ? null
                  : Text(
                      value,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
              trailing: onTap == null ? null : const Icon(Icons.chevron_right),
              onTap: onTap,
            ),
        ],
      ),
    );
  }
}

/// Premiums paid so far, newest first. Only the latest can be removed, so
/// "paid up to" always steps back one premium at a time.
class _PaymentsSection extends ConsumerWidget {
  const _PaymentsSection({required this.policy, required this.payments});

  final Policy policy;
  final List<PremiumPayment> payments;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    PremiumPayment payment,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.paymentRemoveTitle),
        content: Text(l10n.paymentRemoveMessage(formatDate(payment.dueDate))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionRemove),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final repository = await ref.read(policiesRepositoryProvider.future);
      await repository.removePayment(
        payment,
        paidUpTo: dueBefore(policy, payment.dueDate),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return SectionCard(
      title: l10n.paymentsTitle,
      icon: Icons.history,
      color: AppColors.success,
      child: payments.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.paymentsEmpty),
            )
          : Column(
              children: [
                for (final (index, payment) in payments.indexed)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                    ),
                    title: Text(
                      formatRupees(payment.amountPaise),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      l10n.paymentDetails(
                        formatDate(payment.dueDate),
                        formatDate(payment.paidOn),
                        payment.method.label(l10n),
                      ),
                    ),
                    trailing: index == 0
                        ? IconButton(
                            tooltip: l10n.paymentRemove,
                            icon: const Icon(Icons.undo),
                            onPressed: () => _remove(context, ref, payment),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
