import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/contact_links.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/date_form_field.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/search_picker.dart';
import '../../shared/widgets/success_snackbar.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../clients/domain/client_rules.dart';
import 'follow_up.dart';
import 'follow_ups_repository.dart';

/// Opens the follow-up form (new, or [initial] to edit) and saves it.
/// [client] starts a new follow-up for that client.
Future<void> editFollowUp(
  BuildContext context,
  WidgetRef ref, {
  FollowUp? initial,
  Client? client,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final clients = ref.read(clientsProvider).value ?? const <Client>[];
  final result = await showDialog<({FollowUp? save, bool delete})>(
    context: context,
    builder: (context) => _FollowUpDialog(
      initial: initial,
      clients: clients,
      clientId: client?.id,
    ),
  );
  if (result == null) return;
  try {
    final repository = await ref.read(followUpsRepositoryProvider.future);
    if (result.delete) {
      await repository.delete(initial!.id!);
    } else {
      await repository.save(result.save!);
      showSuccess(messenger, l10n.followUpSaved);
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
  }
}

/// Home card: who to call back — overdue first, then the coming week.
class FollowUpsCard extends ConsumerWidget {
  const FollowUpsCard({super.key, required this.clients, required this.today});

  final List<Client> clients;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(followUpsProvider).value ?? const <FollowUp>[];
    final open = openFollowUps(all, today);
    final byId = {for (final c in clients) c.id: c};

    return SectionCard(
      title: l10n.followUpsTitle,
      icon: Icons.phone_callback_outlined,
      color: AppColors.info,
      action: TextButton.icon(
        onPressed: () => editFollowUp(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.followUpAdd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (open.isEmpty) Text(l10n.followUpsNone),
          for (final followUp in open)
            Builder(
              builder: (context) {
                final client = byId[followUp.clientId];
                final name = client?.name ?? followUp.name ?? '—';
                final mobile = client?.mobile ?? followUp.mobile;
                final overdue = followUp.date.isBefore(today);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => editFollowUp(context, ref, initial: followUp),
                  title: Text(
                    followUp.isProspect ? l10n.followUpProspect(name) : name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    [
                      followUp.note,
                      overdue
                          ? l10n.followUpOverdue(formatDate(followUp.date))
                          : l10n.duesInDays(
                              followUp.date.difference(today).inDays,
                            ),
                    ].join(' · '),
                    style: overdue
                        ? const TextStyle(color: AppColors.danger)
                        : null,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (mobile != null)
                        IconButton(
                          tooltip: l10n.clientDetailsCall,
                          icon: const Icon(Icons.call, color: AppColors.info),
                          onPressed: () => launchUrl(
                            callUri(mobile),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                      IconButton(
                        tooltip: l10n.followUpDone,
                        icon: const Icon(
                          Icons.check_circle_outline,
                          color: AppColors.success,
                        ),
                        onPressed: () async {
                          final repository = await ref.read(
                            followUpsRepositoryProvider.future,
                          );
                          await repository.save(followUp.copyWith(done: true));
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _FollowUpDialog extends StatefulWidget {
  const _FollowUpDialog({required this.clients, this.initial, this.clientId});

  final List<Client> clients;
  final FollowUp? initial;
  final String? clientId;

  @override
  State<_FollowUpDialog> createState() => _FollowUpDialogState();
}

class _FollowUpDialogState extends State<_FollowUpDialog> {
  final _formKey = GlobalKey<FormState>();
  late final FollowUp? _initial = widget.initial;
  late String? _clientId = _initial?.clientId ?? widget.clientId;
  late bool _prospect = _initial != null && _initial.isProspect;
  late final _name = TextEditingController(text: _initial?.name);
  late final _mobile = TextEditingController(
    text: _initial?.mobile?.substring(3),
  );
  late final _date = TextEditingController(
    text: formatDate(
      _initial?.date ?? todayInIndia().add(const Duration(days: 1)),
    ),
  );
  late final _note = TextEditingController(text: _initial?.note);

  @override
  void dispose() {
    for (final c in [_name, _mobile, _date, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _clientName =>
      widget.clients.where((c) => c.id == _clientId).firstOrNull?.name;

  Future<void> _pickClient(FormFieldState<void> field) async {
    final l10n = AppLocalizations.of(context);
    final sorted = [...widget.clients]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final choice = await showSearchPicker(
      context,
      searchHint: l10n.clientPickerSearch,
      items: [for (final c in sorted) (id: c.id!, name: c.name)],
    );
    if (choice == null) return;
    setState(() => _clientId = choice.id);
    field.didChange(null);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      save: FollowUp(
        id: _initial?.id,
        date: parseIndianDate(_date.text)!,
        note: _note.text.trim(),
        clientId: _prospect ? null : _clientId,
        name: _prospect ? _name.text.trim() : null,
        mobile: _prospect ? normalizeMobile(_mobile.text) : null,
        done: _initial?.done ?? false,
      ),
      delete: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    const gap = SizedBox(height: 12);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.validationRequired : null;

    return AlertDialog(
      title: Text(_initial == null ? l10n.followUpAdd : l10n.followUpEdit),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.followUpClient)),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.followUpNewPerson),
                  ),
                ],
                selected: {_prospect},
                onSelectionChanged: (s) => setState(() => _prospect = s.single),
              ),
              gap,
              if (_prospect) ...[
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: l10n.personName),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  validator: required,
                ),
                TextFormField(
                  controller: _mobile,
                  decoration: InputDecoration(
                    labelText: l10n.clientFormMobile,
                    prefixText: '+91 ',
                  ),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (value) => normalizeMobile(value ?? '') == null
                      ? l10n.clientFormMobileInvalid
                      : null,
                ),
              ] else
                FormField<void>(
                  validator: (_) =>
                      _clientId == null ? l10n.policyFormChooseClient : null,
                  builder: (field) => InkWell(
                    onTap: () => _pickClient(field),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.followUpClient,
                        errorText: field.errorText,
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                      ),
                      isEmpty: _clientName == null,
                      child: Text(_clientName ?? ''),
                    ),
                  ),
                ),
              gap,
              TextFormField(
                controller: _note,
                decoration: InputDecoration(
                  labelText: l10n.followUpNote,
                  hintText: l10n.followUpNoteHint,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 200,
                validator: required,
              ),
              DateFormField(
                controller: _date,
                labelText: l10n.followUpDate,
                hintText: l10n.clientFormDobHint,
                pickerTooltip: l10n.clientFormDobPick,
                firstDate: DateTime(today.year - 1),
                lastDate: DateTime(today.year + 3),
                validator: (value) => parseIndianDate(value ?? '') == null
                    ? l10n.clientFormDobInvalid
                    : null,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final (days, label) in [
                    (0, l10n.followUpToday),
                    (1, l10n.followUpTomorrow),
                    (3, l10n.followUpIn3Days),
                    (7, l10n.followUpNextWeek),
                  ])
                    ActionChip(
                      label: Text(label),
                      onPressed: () => setState(
                        () => _date.text = formatDate(
                          today.add(Duration(days: days)),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (_initial != null)
          TextButton(
            onPressed: () => Navigator.pop(context, (save: null, delete: true)),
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
