import 'package:flutter/material.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';

typedef PaidUpDates = ({DateTime lastPaid, DateTime? firstUnpaid});

/// Asks when premiums stopped: the due date of the last premium paid
/// (required) and the first unpaid premium (FUP) if the agent knows it from
/// the company's statement. Null if cancelled.
Future<PaidUpDates?> askPaidUpDates(
  BuildContext context, {
  DateTime? lastPaid,
  DateTime? firstUnpaid,
  required DateTime? Function(DateTime lastPaid) usualFirstUnpaid,
}) => showDialog<PaidUpDates>(
  context: context,
  builder: (context) => _PaidUpDialog(
    lastPaid: lastPaid,
    firstUnpaid: firstUnpaid,
    usualFirstUnpaid: usualFirstUnpaid,
  ),
);

class _PaidUpDialog extends StatefulWidget {
  const _PaidUpDialog({
    required this.usualFirstUnpaid,
    this.lastPaid,
    this.firstUnpaid,
  });

  final DateTime? lastPaid;
  final DateTime? firstUnpaid;
  final DateTime? Function(DateTime lastPaid) usualFirstUnpaid;

  @override
  State<_PaidUpDialog> createState() => _PaidUpDialogState();
}

class _PaidUpDialogState extends State<_PaidUpDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _lastPaid = TextEditingController(
    text: widget.lastPaid == null ? null : formatDate(widget.lastPaid!),
  );
  late final _firstUnpaid = TextEditingController(
    text: widget.firstUnpaid == null ? null : formatDate(widget.firstUnpaid!),
  );

  @override
  void initState() {
    super.initState();
    // The "if not known" hint follows the last-paid date as it's typed.
    _lastPaid.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _lastPaid.dispose();
    _firstUnpaid.dispose();
    super.dispose();
  }

  String? _validateLastPaid(String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) return l10n.validationRequired;
    final date = parseIndianDate(value);
    return date == null || date.isAfter(todayInIndia())
        ? l10n.paidUpDateInvalid
        : null;
  }

  String? _validateFirstUnpaid(String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) return null;
    final date = parseIndianDate(value);
    if (date == null) return l10n.paidUpDateInvalid;
    final lastPaid = parseIndianDate(_lastPaid.text);
    return lastPaid != null && !date.isAfter(lastPaid)
        ? l10n.paidUpFupBeforeLastPaid
        : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      lastPaid: parseIndianDate(_lastPaid.text)!,
      firstUnpaid: parseIndianDate(_firstUnpaid.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lastPaid = parseIndianDate(_lastPaid.text);
    final usual = lastPaid == null ? null : widget.usualFirstUnpaid(lastPaid);
    final today = todayInIndia();

    return AlertDialog(
      title: Text(l10n.paidUpDialogTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.paidUpDialogHelp, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              DateFormField(
                controller: _lastPaid,
                labelText: l10n.paidUpLastPaid,
                hintText: l10n.clientFormDobHint,
                pickerTooltip: l10n.paidUpLastPaid,
                firstDate: DateTime(1950),
                lastDate: DateTime(today.year, today.month, today.day),
                validator: _validateLastPaid,
              ),
              const SizedBox(height: 16),
              DateFormField(
                controller: _firstUnpaid,
                labelText: l10n.paidUpFup,
                hintText: l10n.clientFormDobHint,
                pickerTooltip: l10n.paidUpFup,
                firstDate: DateTime(1950),
                lastDate: DateTime(2150),
                validator: _validateFirstUnpaid,
              ),
              if (usual != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.paidUpFupIfUnknown(formatDate(usual)),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.paidUpConfirm)),
      ],
    );
  }
}
