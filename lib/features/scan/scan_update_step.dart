import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/success_snackbar.dart';
import '../clients/data/clients_repository.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy.dart';
import 'scan_rules.dart';
import 'scan_update_rules.dart';
import '../../core/theme/app_icons.dart';

/// After reading a document for an existing policy: each change the
/// document would make, with what's saved now, and a tick to apply it.
class ScanUpdateStep extends ConsumerStatefulWidget {
  const ScanUpdateStep({
    super.key,
    required this.policy,
    required this.fields,
    required this.onScanAgain,
  });

  final Policy policy;
  final Map<String, dynamic> fields;
  final VoidCallback onScanAgain;

  @override
  ConsumerState<ScanUpdateStep> createState() => _ScanUpdateStepState();
}

class _ScanUpdateStepState extends ConsumerState<ScanUpdateStep> {
  late final List<ScanUpdate> _updates;
  late final Set<ScanUpdateField> _ticked;
  late final ScanDraft _draft;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = buildScanDraft(
      widget.fields,
      clientId: widget.policy.clientId,
      clients: ref.read(clientsProvider).value ?? const [],
      today: todayInIndia(),
      knownStart: widget.policy.startDate,
    );
    _updates = proposeUpdates(
      widget.policy,
      _draft.policy,
      premiumFound: !_draft.gaps.contains(ScanGap.premium),
    );
    _ticked = {
      for (final u in _updates)
        if (u.fillsEmpty) u.field,
    };
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final repository = await ref.read(policiesRepositoryProvider.future);
      await repository.save(
        applyUpdates(widget.policy, [
          for (final u in _updates)
            if (_ticked.contains(u.field)) u,
        ]),
      );
      showSuccess(messenger, l10n.scanUpdateSaved);
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }

  String _label(AppLocalizations l10n, ScanUpdateField field) =>
      switch (field) {
        ScanUpdateField.survivalBenefits => l10n.moneyComingBack,
        ScanUpdateField.maturity => l10n.moneyMaturity,
        ScanUpdateField.sumAssured => l10n.scanUpdateSumAssured,
        ScanUpdateField.premium => l10n.scanUpdatePremium,
        ScanUpdateField.policyTerm => l10n.policyDetailsTerm,
        ScanUpdateField.premiumPayingTerm => l10n.scanUpdatePpt,
        ScanUpdateField.planName => l10n.policyDetailsPlan,
        ScanUpdateField.planUin => l10n.policyFormUin,
      };

  /// A saved or scanned value in words; ints are rupees (paise) for sum
  /// assured and premium, years otherwise.
  String _show(AppLocalizations l10n, ScanUpdateField field, Object? value) =>
      switch (value) {
        null => l10n.scanUpdateNothingSaved,
        final List<SurvivalBenefit> benefits => [
          for (final b in benefits)
            '${formatDate(b.date)}: ${formatRupees(b.amountPaise)}',
        ].join('\n'),
        final MaturityValues m => switch (m.type) {
          MaturityType.guaranteed =>
            '${formatRupees(m.guaranteed ?? 0)} (${l10n.scanUpdateGuaranteed})',
          MaturityType.nonGuaranteed => [
            if (m.at4 != null) '${formatRupees(m.at4!)} @ 4%',
            if (m.at8 != null) '${formatRupees(m.at8!)} @ 8%',
          ].join(' · '),
        },
        final int paise
            when field == ScanUpdateField.sumAssured ||
                field == ScanUpdateField.premium =>
          formatRupees(paise),
        final int years => l10n.policyYears(years),
        _ => '$value',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final policy = widget.policy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.policyTileTitle(policy.insurerName, policy.policyNumber),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (_updates.isEmpty)
          SectionCard(
            title: l10n.scanUpdateNothingTitle,
            icon: AppIcons.checkCircleOutline,
            color: AppColors.success,
            child: Text(l10n.scanUpdateNothingHelp),
          )
        else ...[
          Text(l10n.scanUpdateHelp),
          const SizedBox(height: 8),
          for (final update in _updates)
            Card(
              child: CheckboxListTile(
                value: _ticked.contains(update.field),
                onChanged: _saving
                    ? null
                    : (on) => setState(
                        () => on!
                            ? _ticked.add(update.field)
                            : _ticked.remove(update.field),
                      ),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  _label(l10n, update.field),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${l10n.scanUpdateNow}: '
                  '${_show(l10n, update.field, update.current)}\n'
                  '${l10n.scanUpdateDocument}: '
                  '${_show(l10n, update.field, update.proposed)}',
                ),
                isThreeLine: true,
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _ticked.isEmpty || _saving ? null : _apply,
            icon: const Icon(AppIcons.check),
            label: Text(l10n.scanUpdateApply(_ticked.length)),
          ),
        ],
        TextButton.icon(
          onPressed: widget.onScanAgain,
          icon: const Icon(AppIcons.refresh),
          label: Text(l10n.scanAgain),
        ),
      ],
    );
  }
}
