import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../codes/domain/code_rules.dart';
import '../../codes/presentation/company_picker.dart';
import '../data/policies_repository.dart';
import '../domain/motor_details.dart';
import '../domain/policy.dart';
import '../domain/policy_rules.dart';
import '../domain/premium_payment.dart';
import '../domain/renewal_rules.dart';
import 'motor_labels.dart';
import 'policy_item_dialogs.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

/// Renews a health or motor policy for the next term. Everything starts
/// from last year, so usually only the new number and premium change.
class RenewScreen extends ConsumerWidget {
  const RenewScreen({super.key, required this.policyId});

  final String policyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final claims = ref.watch(claimsProvider);

    Widget message(Widget body) => Scaffold(
      appBar: AppBar(title: Text(l10n.renewTitle)),
      body: body,
    );

    if (policies.isLoading || claims.isLoading) {
      return message(const Center(child: CircularProgressIndicator()));
    }
    if (policies.hasError || claims.hasError) {
      return message(
        ErrorState(
          onRetry: () => ref
            ..invalidate(policiesProvider)
            ..invalidate(claimsProvider),
        ),
      );
    }
    final policy = policies.requireValue
        .where((p) => p.id == policyId)
        .firstOrNull;
    if (policy == null) {
      return message(Center(child: Text(l10n.policyNotFound)));
    }

    return _RenewForm(
      policy: policy,
      allPolicies: policies.requireValue,
      claimedThisTerm: claimedThisTerm(policy, claims.requireValue),
    );
  }
}

class _RenewForm extends ConsumerStatefulWidget {
  const _RenewForm({
    required this.policy,
    required this.allPolicies,
    required this.claimedThisTerm,
  });

  final Policy policy;
  final List<Policy> allPolicies;

  /// A claim recorded in the app during this term (costs the motor NCB).
  final bool claimedThisTerm;

  @override
  ConsumerState<_RenewForm> createState() => _RenewFormState();
}

class _RenewFormState extends ConsumerState<_RenewForm> {
  final _formKey = GlobalKey<FormState>();
  late final Policy _policy = widget.policy;
  late final DateTime _suggestedStart = renewalStartDate(_policy);
  late final _start = TextEditingController(text: formatDate(_suggestedStart));
  late final _number = TextEditingController(text: _policy.policyNumber);
  late final _premium = TextEditingController(
    text: paiseToInput(_policy.premiumPaise),
  );
  late final _cover = TextEditingController(
    text: switch (_policy.motor?.idvPaise ?? _policy.sumAssuredPaise) {
      final paise? => paiseToInput(paise),
      null => null,
    },
  );
  late final _bonus = TextEditingController(
    text: switch (_policy.health?.bonusPaise) {
      final paise? => paiseToInput(paise),
      null => null,
    },
  );
  late final _paidOn = TextEditingController(text: formatDate(todayInIndia()));
  late CompanyChoice _company = (
    id: _policy.insurerId,
    name: _policy.insurerName,
  );
  late bool _claimed = widget.claimedThisTerm;
  PaymentMethod _method = PaymentMethod.online;

  /// New expiry per motor part, editable; parts ending with this term are
  /// moved a year on.
  late final Map<MotorPart, TextEditingController> _expiries = {
    if (_policy.motor case final motor?)
      for (final MapEntry(key: part, value: cover) in renewedParts(
        motor,
        _suggestedStart,
      ).entries)
        part: TextEditingController(
          text: cover.expiry == null ? null : formatDate(cover.expiry!),
        ),
  };
  bool _saving = false;

  bool get _isMotor => _policy.motor != null;

  @override
  void dispose() {
    for (final c in [
      _start,
      _number,
      _premium,
      _cover,
      _bonus,
      _paidOn,
      ..._expiries.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _newNcb => _policy.motor == null
      ? null
      : renewedNcb(_policy.motor!, claimed: _claimed);

  Future<void> _save() async {
    if (!validateAndShowFirstError(_formKey)) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final newStart = parseIndianDate(_start.text)!;
    final motor = _policy.motor;
    final renewed = renewPolicy(
      _policy,
      RenewalInput(
        newStart: newStart,
        policyNumber: normalizeCodeNumber(_number.text),
        insurerId: _company.id,
        insurerName: _company.name,
        premiumPaise: parseRupeesToPaise(_premium.text)!,
        coverPaise: parseRupeesToPaise(_cover.text),
        bonusPaise: parseRupeesToPaise(_bonus.text),
        ncbPercent: _newNcb,
        parts: motor == null
            ? null
            : {
                for (final MapEntry(key: part, value: cover)
                    in motor.parts.entries)
                  part: MotorPartCover(
                    premiumPaise: cover.premiumPaise,
                    expiry: parseIndianDate(_expiries[part]!.text),
                  ),
              },
      ),
    );
    final payment = PremiumPayment(
      policyId: renewed.id!,
      clientId: renewed.clientId,
      dueDate: newStart,
      paidOn: parseIndianDate(_paidOn.text)!,
      amountPaise: renewed.premiumPaise,
      method: _method,
    );

    setState(() => _saving = true);
    try {
      final repository = await ref.read(policiesRepositoryProvider.future);
      await repository.renew(renewed, payment);
      final until = renewalStartDate(renewed).subtract(const Duration(days: 1));
      showSuccess(messenger, l10n.renewDone(formatDate(until)));
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = todayInIndia();
    const gap = SizedBox(height: 16);
    final termEnd = _suggestedStart.subtract(const Duration(days: 1));
    final ncb = _policy.motor?.ncbPercent;
    final newNcb = _newNcb;

    String? date(String? value) =>
        parseIndianDate(value ?? '') == null ? l10n.clientFormDobInvalid : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.renewTitle)),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: l10n.policyTileTitle(
                  _policy.insurerName,
                  _policy.policyNumber,
                ),
                icon: _policy.type.icon,
                color: _policy.type.color,
                child: Text(l10n.renewCurrentEnds(formatDate(termEnd))),
              ),
              SectionCard(
                title: l10n.renewNewTerm,
                icon: AppIcons.autorenew,
                color: AppColors.success,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DateFormField(
                      controller: _start,
                      labelText: l10n.renewStart,
                      hintText: l10n.clientFormDobHint,
                      pickerTooltip: l10n.clientFormDobPick,
                      firstDate: DateTime(today.year - 2),
                      lastDate: DateTime(today.year + 2),
                      validator: date,
                    ),
                    gap,
                    InkWell(
                      onTap: () async {
                        final choice = await showCompanyPicker(context);
                        if (choice != null) setState(() => _company = choice);
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.policyFormCompany,
                          helperText: _company.id == _policy.insurerId
                              ? null
                              : l10n.renewSwitched(_policy.insurerName),
                          suffixIcon: const Icon(AppIcons.arrowDropDown),
                        ),
                        child: Text(_company.name),
                      ),
                    ),
                    gap,
                    TextFormField(
                      controller: _number,
                      decoration: InputDecoration(
                        labelText: l10n.policyFormNumber,
                        helperText: _isMotor ? l10n.renewNumberHelp : null,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 40,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.validationRequired;
                        }
                        return isDuplicatePolicyNumber(
                              existing: widget.allPolicies,
                              insurerName: _company.name,
                              policyNumber: value,
                              editingId: _policy.id,
                            )
                            ? l10n.policyFormDuplicateNumber(_company.name)
                            : null;
                      },
                    ),
                    TextFormField(
                      controller: _premium,
                      decoration: rupeeDecoration(l10n.renewPremium),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: requiredAmount(l10n),
                    ),
                    gap,
                    TextFormField(
                      controller: _cover,
                      decoration:
                          rupeeDecoration(
                            _isMotor
                                ? l10n.motorIdv
                                : l10n.policyFormSumInsured,
                          ).copyWith(
                            helperText: _isMotor ? l10n.renewIdvHelp : null,
                          ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: optionalAmount(l10n),
                    ),
                    if (_policy.health != null) ...[
                      gap,
                      TextFormField(
                        controller: _bonus,
                        decoration: rupeeDecoration(l10n.healthBonus),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: optionalAmount(l10n),
                      ),
                    ],
                  ],
                ),
              ),
              if (_isMotor)
                SectionCard(
                  title: l10n.renewMotorTitle,
                  icon: AppIcons.carCrashOutlined,
                  color: AppColors.motor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _claimed,
                        onChanged: (value) => setState(() => _claimed = value),
                        title: Text(l10n.renewClaimed),
                        subtitle: widget.claimedThisTerm
                            ? Text(l10n.renewClaimFound)
                            : null,
                      ),
                      if (ncb != null && newNcb != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.renewNcb(ncb, newNcb),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: newNcb >= ncb
                                  ? AppColors.success
                                  : AppColors.danger,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      for (final MapEntry(key: part, value: controller)
                          in _expiries.entries) ...[
                        const SizedBox(height: 8),
                        DateFormField(
                          controller: controller,
                          labelText: l10n.renewPartExpiry(part.label(l10n)),
                          hintText: l10n.clientFormDobHint,
                          pickerTooltip: l10n.clientFormDobPick,
                          firstDate: DateTime(today.year - 2),
                          lastDate: DateTime(today.year + 6),
                          validator: (value) =>
                              value == null ||
                                  value.isEmpty ||
                                  parseIndianDate(value) != null
                              ? null
                              : l10n.clientFormDobInvalid,
                        ),
                      ],
                    ],
                  ),
                ),
              SectionCard(
                title: l10n.renewPayment,
                icon: AppIcons.paymentsOutlined,
                color: AppColors.money,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DateFormField(
                      controller: _paidOn,
                      labelText: l10n.markPaidOn,
                      hintText: l10n.clientFormDobHint,
                      pickerTooltip: l10n.clientFormDobPick,
                      firstDate: DateTime(today.year - 2),
                      lastDate: DateTime(today.year, today.month, today.day),
                      validator: date,
                    ),
                    gap,
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final method in PaymentMethod.values)
                          ChoiceChip(
                            label: Text(method.label(l10n)),
                            selected: _method == method,
                            onSelected: (_) => setState(() => _method = method),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(AppIcons.autorenew),
                label: Text(l10n.renewSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
