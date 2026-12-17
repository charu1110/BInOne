import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/contact_links.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../clients/domain/client.dart';
import '../../codes/domain/code_rules.dart';
import '../data/policies_repository.dart';
import '../domain/policy.dart';
import '../domain/policy_status.dart';
import '../domain/premium_payment.dart';
import 'policy_item_dialogs.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

/// Asks for the payment details of the next unpaid premium and records it,
/// then celebrates with the next due date. Used on the policy page and the
/// Dues tab.
Future<void> markPremiumPaid(
  BuildContext context,
  WidgetRef ref,
  Policy policy,
) async {
  final due = nextUnpaidDue(policy);
  if (due == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);

  final payment = await showDialog<PremiumPayment>(
    context: context,
    builder: (context) => _MarkPaidDialog(policy: policy, due: due),
  );
  if (payment == null) return;

  try {
    final repository = await ref.read(policiesRepositoryProvider.future);
    await repository.recordPayment(payment);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    return;
  }
  final next = nextUnpaidDue(policy.copyWith(paidUpTo: due));
  showSuccess(
    messenger,
    next == null
        ? l10n.markPaidDoneNoMore
        : l10n.markPaidDone(formatDate(next)),
  );
}

class _MarkPaidDialog extends StatefulWidget {
  const _MarkPaidDialog({required this.policy, required this.due});

  final Policy policy;
  final DateTime due;

  @override
  State<_MarkPaidDialog> createState() => _MarkPaidDialogState();
}

class _MarkPaidDialogState extends State<_MarkPaidDialog> {
  final _formKey = GlobalKey<FormState>();
  final _paidOn = TextEditingController(text: formatDate(todayInIndia()));
  late final _amount = TextEditingController(
    text: paiseToInput(widget.policy.premiumPaise),
  );
  final _receipt = TextEditingController();
  PaymentMethod _method = PaymentMethod.online;

  @override
  void dispose() {
    _paidOn.dispose();
    _amount.dispose();
    _receipt.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PremiumPayment(
        policyId: widget.policy.id!,
        clientId: widget.policy.clientId,
        dueDate: widget.due,
        paidOn: parseIndianDate(_paidOn.text)!,
        amountPaise: parseRupeesToPaise(_amount.text)!,
        method: _method,
        receiptNumber: cleanOptional(_receipt.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();

    return AlertDialog(
      title: Text(l10n.markPaidTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.markPaidFor(formatDate(widget.due))),
              const SizedBox(height: 16),
              DateFormField(
                controller: _paidOn,
                labelText: l10n.markPaidOn,
                hintText: l10n.clientFormDobHint,
                pickerTooltip: l10n.clientFormDobPick,
                firstDate: DateTime(1950),
                lastDate: DateTime(today.year, today.month, today.day),
                validator: (value) => parseIndianDate(value ?? '') == null
                    ? l10n.clientFormDobInvalid
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                decoration: rupeeDecoration(l10n.markPaidAmount),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: requiredAmount(l10n),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.markPaidMethod,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _receipt,
                decoration: InputDecoration(labelText: l10n.markPaidReceipt),
                maxLength: 60,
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
        FilledButton(onPressed: _submit, child: Text(l10n.markPaid)),
      ],
    );
  }
}

enum ReminderLanguage { english, hindi }

/// The ready-to-send WhatsApp text for [policy]'s next premium, in
/// [language]. Its wording follows the status: due, overdue or lapsed.
String reminderMessage(
  AppLocalizations l10n,
  ReminderLanguage language, {
  required Client client,
  required Policy policy,
  required PolicyState state,
}) {
  final name = client.name.split(' ').first;
  final company = policy.insurerName;
  final number = policy.policyNumber;
  final amount = formatRupees(policy.premiumPaise);
  final date = formatDate(state.nextDue!);
  final hindi = language == ReminderLanguage.hindi;

  switch (state.status) {
    case LiveStatus.expired:
      return hindi
          ? l10n.reminderExpiredHi(name, company, number, date)
          : l10n.reminderExpiredEn(name, company, number, date);
    case LiveStatus.lapsed:
      return hindi
          ? l10n.reminderLapsedHi(name, company, number, amount, date)
          : l10n.reminderLapsedEn(name, company, number, amount, date);
    case LiveStatus.inGrace:
      final graceEnd = formatDate(state.graceEnd!);
      return hindi
          ? l10n.reminderOverdueHi(
              name,
              company,
              number,
              amount,
              date,
              graceEnd,
            )
          : l10n.reminderOverdueEn(
              name,
              company,
              number,
              amount,
              date,
              graceEnd,
            );
    default:
      return hindi
          ? l10n.reminderDueHi(name, company, number, amount, date)
          : l10n.reminderDueEn(name, company, number, amount, date);
  }
}

/// Asks whether a message should go in English or Hindi; null if
/// dismissed.
Future<ReminderLanguage?> pickReminderLanguage(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<ReminderLanguage>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.reminderLanguageTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final (language, label) in [
            (ReminderLanguage.english, l10n.reminderEnglish),
            (ReminderLanguage.hindi, l10n.reminderHindi),
          ])
            ListTile(
              leading: const Icon(AppIcons.chat, color: AppColors.whatsapp),
              title: Text(label),
              onTap: () => Navigator.pop(context, language),
            ),
        ],
      ),
    ),
  );
}

/// Opens WhatsApp on [mobile] with [message] typed in, or says it
/// couldn't.
Future<void> openWhatsAppMessage(
  BuildContext context,
  String mobile,
  String? message,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final couldNotOpen = AppLocalizations.of(context).clientDetailsCouldNotOpen;
  bool opened;
  try {
    opened = await launchUrl(
      whatsAppUri(mobile, message: message),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    opened = false;
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(couldNotOpen)));
}

/// Asks English or Hindi, then opens WhatsApp with the reminder typed in for
/// the client — the agent only presses Send.
Future<void> sendPremiumReminder(
  BuildContext context, {
  required Client client,
  required Policy policy,
  required PolicyState state,
}) async {
  if (state.nextDue == null) return;
  final l10n = AppLocalizations.of(context);
  final language = await pickReminderLanguage(context);
  if (language == null || !context.mounted) return;
  await openWhatsAppMessage(
    context,
    client.mobile,
    reminderMessage(
      l10n,
      language,
      client: client,
      policy: policy,
      state: state,
    ),
  );
}
