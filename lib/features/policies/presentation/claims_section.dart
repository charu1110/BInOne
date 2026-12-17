import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../codes/domain/code_rules.dart';
import '../data/policies_repository.dart';
import '../domain/claim.dart';
import '../domain/motor_rules.dart';
import '../domain/policy.dart';
import '../domain/policy_year.dart';
import 'policy_item_dialogs.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

/// Claims on a policy: each with its status colour, and a button to add
/// one. Tapping a claim updates it (e.g. filed → settled).
class ClaimsSection extends ConsumerWidget {
  const ClaimsSection({
    super.key,
    required this.policy,
    required this.memberNames,
  });

  final Policy policy;

  /// Who the claim can be for: health members' names (empty for others).
  final List<String> memberNames;

  Future<void> _open(BuildContext context, WidgetRef ref, Claim? claim) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<_ClaimResult>(
      context: context,
      builder: (context) => _ClaimDialog(
        policy: policy,
        initial: claim,
        memberNames: memberNames,
      ),
    );
    if (result == null) return;
    try {
      final repository = await ref.read(policiesRepositoryProvider.future);
      if (result.delete) {
        await repository.deleteClaim(claim!.id!);
      } else {
        await repository.saveClaim(result.claim!);
        showSuccess(messenger, l10n.claimSaved);
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final claims = [
      for (final claim in ref.watch(claimsProvider).value ?? const <Claim>[])
        if (claim.policyId == policy.id) claim,
    ]..sort((a, b) => b.date.compareTo(a.date));

    return SectionCard(
      title: l10n.claimsTitle,
      icon: AppIcons.medicalServicesOutlined,
      color: AppColors.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (claims.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(l10n.claimsNone),
            ),
          for (final claim in claims)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                [formatDate(claim.date), ?claim.claimFor].join(' · '),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      ?claim.place,
                      if (claim.claimedPaise != null)
                        l10n.claimClaimedShort(
                          formatRupees(claim.claimedPaise!),
                        ),
                      if (claim.settledPaise != null)
                        l10n.claimSettledShort(
                          formatRupees(claim.settledPaise!),
                        ),
                    ].join(' · '),
                  ),
                  const SizedBox(height: 4),
                  ToneBadge(
                    label: claim.status.label(l10n),
                    color: claim.status.color,
                  ),
                ],
              ),
              trailing: const Icon(AppIcons.editOutlined),
              onTap: () => _open(context, ref, claim),
            ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: () => _open(context, ref, null),
            icon: const Icon(AppIcons.add),
            label: Text(l10n.claimAdd),
          ),
        ],
      ),
    );
  }
}

class _ClaimResult {
  const _ClaimResult.save(Claim this.claim) : delete = false;
  const _ClaimResult.delete() : claim = null, delete = true;

  final Claim? claim;
  final bool delete;
}

class _ClaimDialog extends StatefulWidget {
  const _ClaimDialog({
    required this.policy,
    required this.memberNames,
    this.initial,
  });

  final Policy policy;
  final List<String> memberNames;
  final Claim? initial;

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Claim? _initial = widget.initial;
  late final _date = TextEditingController(
    text: _initial == null ? null : formatDate(_initial.date),
  );
  // A motor claim is for the vehicle: start with its number.
  late final _claimFor = TextEditingController(
    text:
        _initial?.claimFor ??
        switch (widget.policy.motor?.registrationNumber) {
          final plate? => formatRegistration(plate),
          null => null,
        },
  );
  late final _place = TextEditingController(text: _initial?.place);
  late final _number = TextEditingController(text: _initial?.claimNumber);
  late final _claimed = TextEditingController(
    text: _initial?.claimedPaise == null
        ? null
        : paiseToInput(_initial!.claimedPaise!),
  );
  late final _settled = TextEditingController(
    text: _initial?.settledPaise == null
        ? null
        : paiseToInput(_initial!.settledPaise!),
  );
  late final _note = TextEditingController(text: _initial?.note);
  late ClaimStatus _status = _initial?.status ?? ClaimStatus.filed;
  late ClaimSettlement? _settlement = _initial?.settlement;

  @override
  void dispose() {
    for (final c in [
      _date,
      _claimFor,
      _place,
      _number,
      _claimed,
      _settled,
      _note,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _ClaimResult.save(
        Claim(
          id: _initial?.id,
          policyId: widget.policy.id!,
          clientId: widget.policy.clientId,
          date: parseIndianDate(_date.text)!,
          status: _status,
          settlement: _settlement,
          claimFor: cleanOptional(_claimFor.text),
          place: cleanOptional(_place.text),
          claimNumber: cleanOptional(_number.text),
          claimedPaise: parseRupeesToPaise(_claimed.text),
          settledPaise: parseRupeesToPaise(_settled.text),
          note: cleanOptional(_note.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = todayInIndia();
    const gap = SizedBox(height: 12);

    return AlertDialog(
      title: Text(_initial == null ? l10n.claimAdd : l10n.claimEdit),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DateFormField(
                controller: _date,
                labelText: l10n.claimDate,
                hintText: l10n.clientFormDobHint,
                pickerTooltip: l10n.clientFormDobPick,
                firstDate: DateTime(1990),
                lastDate: DateTime(today.year, today.month, today.day),
                validator: (value) => parseIndianDate(value ?? '') == null
                    ? l10n.clientFormDobInvalid
                    : null,
              ),
              gap,
              Text(l10n.claimStatus, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final status in ClaimStatus.values)
                    ChoiceChip(
                      label: Text(status.label(l10n)),
                      selected: _status == status,
                      selectedColor: Tone.of(context, status.color).container,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                ],
              ),
              gap,
              Wrap(
                spacing: 6,
                children: [
                  for (final (value, label) in [
                    (ClaimSettlement.cashless, l10n.claimCashless),
                    (ClaimSettlement.reimbursement, l10n.claimReimbursement),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _settlement == value,
                      onSelected: (selected) =>
                          setState(() => _settlement = selected ? value : null),
                    ),
                ],
              ),
              gap,
              TextFormField(
                controller: _claimFor,
                decoration: InputDecoration(labelText: l10n.claimFor),
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
              ),
              if (widget.memberNames.length > 1)
                Wrap(
                  spacing: 6,
                  children: [
                    for (final name in widget.memberNames)
                      ActionChip(
                        label: Text(name),
                        onPressed: () => setState(() => _claimFor.text = name),
                      ),
                  ],
                ),
              TextFormField(
                controller: _place,
                decoration: InputDecoration(labelText: l10n.claimPlace),
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
              ),
              TextFormField(
                controller: _number,
                decoration: InputDecoration(labelText: l10n.claimNumber),
                maxLength: 40,
              ),
              TextFormField(
                controller: _claimed,
                decoration: rupeeDecoration(l10n.claimClaimed),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: optionalAmount(l10n),
              ),
              gap,
              TextFormField(
                controller: _settled,
                decoration: rupeeDecoration(l10n.claimSettledAmount),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: optionalAmount(l10n),
              ),
              gap,
              TextFormField(
                controller: _note,
                decoration: InputDecoration(labelText: l10n.policyFormNote),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 500,
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (_initial != null)
          TextButton(
            onPressed: () =>
                Navigator.pop(context, const _ClaimResult.delete()),
            child: Text(l10n.actionDelete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
      ],
    );
  }
}

/// Past years of a renewed policy, newest first.
class PolicyHistoryCard extends StatelessWidget {
  const PolicyHistoryCard({super.key, required this.history});

  final List<PolicyYear> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.historyTitle,
      icon: AppIcons.history,
      color: AppColors.neutral,
      child: Column(
        children: [
          for (final year in history.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${formatDate(year.startDate)} – ${formatDate(year.endDate)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  l10n.policyTileTitle(year.insurerName, year.policyNumber),
                  formatRupees(year.premiumPaise),
                  if (year.coverPaise != null)
                    l10n.historyCover(formatRupees(year.coverPaise!)),
                  if (year.ncbPercent != null)
                    l10n.historyNcb(year.ncbPercent!),
                  if (year.bonusPaise != null)
                    l10n.historyBonus(formatRupees(year.bonusPaise!)),
                ].join(' · '),
              ),
            ),
        ],
      ),
    );
  }
}
