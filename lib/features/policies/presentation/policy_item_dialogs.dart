import 'package:flutter/material.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../clients/domain/client.dart';
import '../../clients/presentation/client_labels.dart';
import '../../codes/domain/code_rules.dart';
import '../domain/policy.dart';
import '../domain/policy_rules.dart';
import '../../../core/theme/app_icons.dart';

/// Validator for an optional rupee amount.
String? Function(String?) optionalAmount(AppLocalizations l10n) => (value) {
  final text = value?.trim() ?? '';
  return text.isEmpty || parseRupeesToPaise(text) != null
      ? null
      : l10n.policyFormAmountInvalid;
};

/// Validator for a required rupee amount.
String? Function(String?) requiredAmount(AppLocalizations l10n) => (value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return l10n.validationRequired;
  return parseRupeesToPaise(text) == null ? l10n.policyFormAmountInvalid : null;
};

InputDecoration rupeeDecoration(String label) =>
    InputDecoration(labelText: label, prefixText: '₹ ');

const _amountKeyboard = TextInputType.numberWithOptions(decimal: true);

/// Shared frame for the small add/edit dialogs: a form, Cancel and OK.
class _ItemDialog extends StatelessWidget {
  const _ItemDialog({
    required this.title,
    required this.formKey,
    required this.onSubmit,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: onSubmit, child: Text(l10n.actionOk)),
      ],
    );
  }
}

/// What the agent picked in "Is the nominee one of the family?".
sealed class FamilyNomineeChoice {
  const FamilyNomineeChoice();
}

class FamilyMemberNominee extends FamilyNomineeChoice {
  const FamilyMemberNominee(this.person);
  final Client person;
}

class SomeoneElseNominee extends FamilyNomineeChoice {
  const SomeoneElseNominee();
}

/// Lists [choices] (with their relation to the insured when known) and
/// "Someone else"; null if dismissed.
Future<FamilyNomineeChoice?> askFamilyNominee(
  BuildContext context, {
  required List<Client> choices,
  required FamilyRelation? Function(Client) relationOf,
}) {
  final l10n = AppLocalizations.of(context);
  final today = todayInIndia();
  return showModalBottomSheet<FamilyNomineeChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.nomineeFromFamilyTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final person in choices)
            ListTile(
              leading: const Icon(AppIcons.personOutline),
              title: Text(person.name),
              subtitle: Text(
                [
                  ?relationOf(person)?.label(l10n),
                  l10n.nomineeAge(ageOn(person.dateOfBirth, today)),
                ].join(' · '),
              ),
              onTap: () => Navigator.pop(context, FamilyMemberNominee(person)),
            ),
          ListTile(
            leading: const Icon(AppIcons.personAddAlt),
            title: Text(l10n.nomineeSomeoneElse),
            onTap: () => Navigator.pop(context, const SomeoneElseNominee()),
          ),
        ],
      ),
    ),
  );
}

Future<Nominee?> showNomineeDialog(
  BuildContext context, {
  Nominee? initial,
  required int suggestedShare,
}) {
  return showDialog<Nominee>(
    context: context,
    builder: (context) =>
        _NomineeDialog(initial: initial, suggestedShare: suggestedShare),
  );
}

class _NomineeDialog extends StatefulWidget {
  const _NomineeDialog({this.initial, required this.suggestedShare});

  final Nominee? initial;
  final int suggestedShare;

  @override
  State<_NomineeDialog> createState() => _NomineeDialogState();
}

class _NomineeDialogState extends State<_NomineeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _dateOfBirth = TextEditingController(
    text: widget.initial?.dateOfBirth == null
        ? null
        : formatDate(widget.initial!.dateOfBirth!),
  );
  late final _share = TextEditingController(
    text: '${widget.initial?.sharePercent ?? widget.suggestedShare}',
  );
  late final _appointee = TextEditingController(
    text: widget.initial?.appointeeName,
  );
  late FamilyRelation? _relation = widget.initial?.relation;

  @override
  void initState() {
    super.initState();
    // Rebuild when the birth date changes, to show or hide the appointee.
    _dateOfBirth.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _dateOfBirth, _share, _appointee]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isMinor =>
      isMinor(parseIndianDate(_dateOfBirth.text), todayInIndia());

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Nominee(
        name: _name.text.trim(),
        sharePercent: int.parse(_share.text),
        relation: _relation,
        dateOfBirth: parseIndianDate(_dateOfBirth.text),
        appointeeName: _isMinor ? cleanOptional(_appointee.text) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.validationRequired : null;

    return _ItemDialog(
      title: l10n.policyFormAddNominee,
      formKey: _formKey,
      onSubmit: _submit,
      children: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: l10n.nomineeName),
          textCapitalization: TextCapitalization.words,
          maxLength: 100,
          validator: required,
        ),
        DropdownButtonFormField<FamilyRelation>(
          initialValue: _relation,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.nomineeRelation),
          items: [
            for (final relation in FamilyRelation.values)
              DropdownMenuItem(
                value: relation,
                child: Text(relation.label(l10n)),
              ),
          ],
          onChanged: (value) => setState(() => _relation = value),
        ),
        const SizedBox(height: 16),
        DateFormField(
          controller: _dateOfBirth,
          labelText: l10n.nomineeDob,
          hintText: l10n.clientFormDobHint,
          pickerTooltip: l10n.clientFormDobPick,
          firstDate: DateTime(today.year - 120),
          lastDate: DateTime(today.year, today.month, today.day),
          validator: (value) =>
              value == null || value.isEmpty || parseIndianDate(value) != null
              ? null
              : l10n.clientFormDobInvalid,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _share,
          decoration: InputDecoration(labelText: l10n.nomineeShare),
          keyboardType: TextInputType.number,
          validator: (value) {
            final share = int.tryParse(value ?? '');
            return share == null || share < 1 || share > 100
                ? l10n.nomineeShareInvalid
                : null;
          },
        ),
        if (_isMinor)
          TextFormField(
            controller: _appointee,
            decoration: InputDecoration(labelText: l10n.nomineeAppointee),
            textCapitalization: TextCapitalization.words,
            maxLength: 100,
            validator: required,
          ),
      ],
    );
  }
}

Future<Rider?> showRiderDialog(BuildContext context, {Rider? initial}) {
  return showDialog<Rider>(
    context: context,
    builder: (context) => _RiderDialog(initial: initial),
  );
}

class _RiderDialog extends StatefulWidget {
  const _RiderDialog({this.initial});

  final Rider? initial;

  @override
  State<_RiderDialog> createState() => _RiderDialogState();
}

class _RiderDialogState extends State<_RiderDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _cover = TextEditingController(
    text: _input(widget.initial?.coverPaise),
  );
  late final _premium = TextEditingController(
    text: _input(widget.initial?.premiumPaise),
  );

  static String? _input(int? paise) =>
      paise == null ? null : paiseToInput(paise);

  @override
  void dispose() {
    for (final c in [_name, _cover, _premium]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Rider(
        name: _name.text.trim(),
        coverPaise: parseRupeesToPaise(_cover.text),
        premiumPaise: parseRupeesToPaise(_premium.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ItemDialog(
      title: l10n.policyFormAddRider,
      formKey: _formKey,
      onSubmit: _submit,
      children: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: l10n.riderName),
          textCapitalization: TextCapitalization.sentences,
          maxLength: 100,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l10n.validationRequired : null,
        ),
        TextFormField(
          controller: _cover,
          decoration: rupeeDecoration(l10n.riderCover),
          keyboardType: _amountKeyboard,
          validator: optionalAmount(l10n),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _premium,
          decoration: rupeeDecoration(l10n.riderPremium),
          keyboardType: _amountKeyboard,
          validator: optionalAmount(l10n),
        ),
      ],
    );
  }
}

Future<SurvivalBenefit?> showBenefitDialog(
  BuildContext context, {
  SurvivalBenefit? initial,
}) {
  return showDialog<SurvivalBenefit>(
    context: context,
    builder: (context) => _BenefitDialog(initial: initial),
  );
}

class _BenefitDialog extends StatefulWidget {
  const _BenefitDialog({this.initial});

  final SurvivalBenefit? initial;

  @override
  State<_BenefitDialog> createState() => _BenefitDialogState();
}

class _BenefitDialogState extends State<_BenefitDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _date = TextEditingController(
    text: widget.initial == null ? null : formatDate(widget.initial!.date),
  );
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? null
        : paiseToInput(widget.initial!.amountPaise),
  );

  @override
  void dispose() {
    _date.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      SurvivalBenefit(
        date: parseIndianDate(_date.text)!,
        amountPaise: parseRupeesToPaise(_amount.text)!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ItemDialog(
      title: l10n.policyFormAddBenefit,
      formKey: _formKey,
      onSubmit: _submit,
      children: [
        DateFormField(
          controller: _date,
          labelText: l10n.benefitDate,
          hintText: l10n.clientFormDobHint,
          pickerTooltip: l10n.clientFormDobPick,
          firstDate: DateTime(1950),
          lastDate: DateTime(2150),
          validator: (value) => parseIndianDate(value ?? '') == null
              ? l10n.validationRequired
              : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amount,
          decoration: rupeeDecoration(l10n.benefitAmount),
          keyboardType: _amountKeyboard,
          validator: requiredAmount(l10n),
        ),
      ],
    );
  }
}

typedef PayoutPattern = ({int firstAfterYears, int everyYears, int percent});

/// Asks for a payout pattern: first payout after N years, then every M
/// years, X% of sum assured.
Future<PayoutPattern?> showPayoutPatternDialog(BuildContext context) {
  return showDialog<PayoutPattern>(
    context: context,
    builder: (context) => const _PayoutPatternDialog(),
  );
}

class _PayoutPatternDialog extends StatefulWidget {
  const _PayoutPatternDialog();

  @override
  State<_PayoutPatternDialog> createState() => _PayoutPatternDialogState();
}

class _PayoutPatternDialogState extends State<_PayoutPatternDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstAfter = TextEditingController();
  final _every = TextEditingController();
  final _percent = TextEditingController();

  @override
  void dispose() {
    for (final c in [_firstAfter, _every, _percent]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      firstAfterYears: int.parse(_firstAfter.text),
      everyYears: int.parse(_every.text),
      percent: int.parse(_percent.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? Function(String?) range(int max, String error) => (value) {
      final number = int.tryParse(value ?? '');
      return number == null || number < 1 || number > max ? error : null;
    };

    Widget field(
      TextEditingController controller,
      String label,
      int max,
      String error,
    ) => TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      validator: range(max, error),
    );

    return _ItemDialog(
      title: l10n.payoutPatternTitle,
      formKey: _formKey,
      onSubmit: _submit,
      children: [
        Text(l10n.payoutPatternHelp),
        const SizedBox(height: 8),
        field(
          _firstAfter,
          l10n.payoutPatternFirst,
          100,
          l10n.policyFormYearsInvalid,
        ),
        field(
          _every,
          l10n.payoutPatternEvery,
          100,
          l10n.policyFormYearsInvalid,
        ),
        field(
          _percent,
          l10n.payoutPatternPercent,
          100,
          l10n.nomineeShareInvalid,
        ),
      ],
    );
  }
}
