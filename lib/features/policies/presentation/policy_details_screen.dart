import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/blue_header.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/data/clients_repository.dart';
import '../../clients/domain/client.dart';
import '../../clients/presentation/client_labels.dart';
import '../../codes/data/codes_repository.dart';
import '../data/policies_repository.dart';
import '../domain/claim.dart';
import '../domain/health_rules.dart';
import '../domain/motor_rules.dart';
import '../domain/paid_up_rules.dart';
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
import 'money_card.dart';
import 'motor_details_cards.dart';
import 'paid_up_summary.dart';
import 'policy_labels.dart';
import 'premium_actions.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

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
        final clients = ref.watch(clientsProvider).value ?? const <Client>[];
        final owner = clients.where((c) => c.id == policy.clientId).firstOrNull;
        return Scaffold(
          appBar: AppBar(
            // Square bottom: the blue panel below continues it.
            shape: const RoundedRectangleBorder(),
            title: Text(owner?.name ?? policy.policyNumber),
            actions: [
              // Fill money-backs, maturity etc. from an illustration or
              // schedule.
              IconButton(
                tooltip: l10n.scanUpdateTitle,
                icon: const Icon(AppIcons.documentScannerOutlined),
                onPressed: () => context.push(AppRoutes.policyScan(policyId)),
              ),
              IconButton(
                tooltip: l10n.policyDetailsEdit,
                icon: const Icon(AppIcons.editOutlined),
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

/// Which part of the policy page is shown under the key facts.
enum _Tab { details, payments, claims, documents }

class _PolicyDetails extends ConsumerStatefulWidget {
  const _PolicyDetails({required this.policy});

  final Policy policy;

  @override
  ConsumerState<_PolicyDetails> createState() => _PolicyDetailsState();
}

class _PolicyDetailsState extends ConsumerState<_PolicyDetails> {
  _Tab _tab = _Tab.details;

  Policy get policy => widget.policy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider).value ?? const <Client>[];
    final codes = ref.watch(codesProvider).value ?? const [];
    final payments = <PremiumPayment>[
      for (final payment
          in ref.watch(paymentsProvider).value ?? const <PremiumPayment>[])
        if (payment.policyId == policy.id) payment,
    ]..sort((a, b) => b.dueDate.compareTo(a.dueDate));
    final claimCount = [
      for (final claim in ref.watch(claimsProvider).value ?? const <Claim>[])
        if (claim.policyId == policy.id) claim,
    ].length;
    Client? clientById(String? id) =>
        clients.where((c) => c.id == id).firstOrNull;

    final proposer = clientById(policy.clientId);
    final insured = policy.insured;
    final insuredClient = clientById(insured?.clientId);
    final payingYears = premiumPayingYears(policy);
    final today = todayInIndia();
    final state = policyState(policy, today);
    final maturesOn = maturityDate(policy);
    final fields = fieldsFor(policy.type, policy.kindId);

    String years(int count) => l10n.policyYears(count);

    final details = <Widget>[
      // Money first: what customers ask about most.
      if (MoneyCard.hasContent(policy)) MoneyCard(policy: policy, today: today),
      _Section(
        title: l10n.policyDetailsPeople,
        icon: AppIcons.peopleOutline,
        color: AppColors.people,
        rows: [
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
          for (final nominee in policy.nominees)
            (
              l10n.policyDetailsNominee,
              [
                nominee.name,
                ?nominee.relation?.label(l10n),
                l10n.nomineeSummary(nominee.sharePercent),
                if (nominee.appointeeName != null)
                  l10n.nomineeAppointeeSummary(nominee.appointeeName!),
              ].join(' · '),
              null,
            ),
        ],
      ),
      _Section(
        title: l10n.policyDetailsPlanTitle,
        icon: AppIcons.articleOutlined,
        color: AppColors.money,
        rows: [
          if (policy.planName != null)
            (l10n.policyDetailsPlan, policy.planName!, null),
          if (policy.planUin != null)
            (l10n.policyFormUin, policy.planUin!, null),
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
          if (policy.policyTermYears != null)
            (l10n.policyDetailsTerm, years(policy.policyTermYears!), null),
        ],
      ),
      ...healthDetailsCards(context, policy, clients),
      ...motorDetailsCards(context, policy),
      // Life policies show these in the Money card.
      if (!MoneyCard.hasContent(policy))
        if (_benefitRows(l10n, maturesOn, fields) case final rows
            when rows.isNotEmpty)
          _Section(
            title: l10n.policyDetailsBenefits,
            icon: AppIcons.savingsOutlined,
            color: AppColors.success,
            rows: rows,
          ),
      if (policy.riders.isNotEmpty)
        _Section(
          title: l10n.policyFormRiders,
          icon: AppIcons.addModeratorOutlined,
          color: AppColors.life,
          rows: [
            for (final rider in policy.riders)
              (
                rider.name,
                [
                  if (rider.coverPaise != null) formatRupees(rider.coverPaise!),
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
          icon: AppIcons.receiptLongOutlined,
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
      if (policy.history.isNotEmpty) PolicyHistoryCard(history: policy.history),
      if (policy.note != null)
        _Section(
          title: l10n.policyFormNote,
          icon: AppIcons.stickyNote2Outlined,
          color: AppColors.neutral,
          rows: [(policy.note!, '', null)],
        ),
    ];

    final parts = <Widget>[
      _StatusBanner(policy: policy, state: state, client: proposer),
      const SizedBox(height: 12),
      _KeyFacts(policy: policy, state: state, fields: fields),
      const SizedBox(height: 12),
      ...switch (_tab) {
        _Tab.details => details,
        _Tab.payments => [
          if (policy.paymentMode != null)
            _PaymentsSection(policy: policy, payments: payments)
          else
            Text(l10n.paymentsNoSchedule),
        ],
        _Tab.claims => [
          ClaimsSection(
            policy: policy,
            memberNames: [
              for (final member in policy.health?.members ?? const [])
                healthMemberName(member, clients),
            ],
          ),
        ],
        _Tab.documents => [
          SectionCard(
            title: l10n.tabDocs,
            icon: AppIcons.folderOpenOutlined,
            color: AppColors.neutral,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.scanUpdateDocsHelp),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      context.push(AppRoutes.policyScan(policy.id!)),
                  icon: const Icon(AppIcons.documentScannerOutlined),
                  label: Text(l10n.scanUpdateTitle),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.documentsSoon,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      },
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        BlueHeader(
          children: [
            _Header(policy: policy, proposer: proposer),
            HeaderTabs<_Tab>(
              tabs: {
                _Tab.details: l10n.tabDetails,
                _Tab.payments: l10n.tabPayments(payments.length),
                _Tab.claims: l10n.tabClaims(claimCount),
                _Tab.documents: l10n.tabDocs,
              },
              selected: _tab,
              onSelected: (tab) => setState(() => _tab = tab),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final part in parts)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: part,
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

/// Company, kind, number and client, in white on the blue panel.
class _Header extends StatelessWidget {
  const _Header({required this.policy, required this.proposer});

  final Policy policy;
  final Client? proposer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final client = proposer;

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white.withValues(alpha: 0.18),
          child: Icon(policy.type.icon, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${policy.insurerName} · ${policy.kindLabel(l10n)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.policyNumberLine(policy.policyNumber),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
              ),
              if (client != null)
                InkWell(
                  onTap: () =>
                      context.push(AppRoutes.clientDetails(client.id!)),
                  child: Text(
                    client.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white70,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The facts an agent looks for first, two per row, on one screen.
class _KeyFacts extends StatelessWidget {
  const _KeyFacts({
    required this.policy,
    required this.state,
    required this.fields,
  });

  final Policy policy;
  final PolicyState state;
  final PolicyTypeFields fields;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mode = policy.paymentMode;
    final motor = policy.motor;
    final firstExpiry = motor == null ? null : firstMotorRenewal(motor);
    final cover = switch (policy.type) {
      PolicyType.health => totalHealthCoverPaise(policy),
      PolicyType.motor => motor?.idvPaise,
      _ => policy.sumAssuredPaise,
    };
    final maturesOn = maturityDate(policy);
    final facts = <(String, String)>[
      (
        l10n.policyDetailsPremium,
        mode == null
            ? formatRupees(policy.premiumPaise)
            : l10n.policyPremiumEvery(
                formatRupees(policy.premiumPaise),
                mode.label(l10n),
              ),
      ),
      (
        l10n.factNextDue,
        state.nextDue == null ? '—' : formatDate(state.nextDue!),
      ),
      if (cover != null)
        (
          switch (policy.type) {
            PolicyType.health => l10n.healthTotalCover,
            PolicyType.motor => l10n.motorIdvShort,
            _ =>
              fields.cover == CoverKind.sumInsured
                  ? l10n.policyDetailsSumInsured
                  : l10n.policyDetailsSumAssured,
          },
          formatRupees(cover),
        ),
      (l10n.policyDetailsStart, formatDate(policy.startDate)),
      if (firstExpiry != null) (l10n.factExpires, formatDate(firstExpiry)),
      if (maturesOn != null && fields.maturity)
        (l10n.policyDetailsMaturityDate, formatDate(maturesOn)),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 16) / 2;
            return Wrap(
              spacing: 16,
              children: [
                for (final (label, value) in facts)
                  SizedBox(
                    width: width,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            value,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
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
      LiveStatus.expired => l10n.bannerExpired(formatDate(due!)),
      LiveStatus.matured => l10n.bannerMatured,
      LiveStatus.paidUp => l10n.bannerPaidUp,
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
            if (status == LiveStatus.paidUp)
              if (paidUpFacts(policy) case final facts?) ...[
                const SizedBox(height: 4),
                PaidUpSummary(
                  facts: facts,
                  today: today,
                  color: tone.onContainer,
                ),
              ],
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
                            ? AppIcons.autorenew
                            : AppIcons.checkCircleOutline,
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
                        icon: const Icon(AppIcons.chatOutlined),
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
              trailing: onTap == null
                  ? null
                  : const Icon(AppIcons.chevronRight),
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
      icon: AppIcons.history,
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
                      AppIcons.checkCircle,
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
                            icon: const Icon(AppIcons.undo),
                            onPressed: () => _remove(context, ref, payment),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
