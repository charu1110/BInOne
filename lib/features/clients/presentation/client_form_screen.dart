import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/client_classes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../codes/domain/code_rules.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy_rules.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_prefill.dart';
import '../domain/client_rules.dart';
import '../domain/family_rules.dart';
import 'client_labels.dart';
import '../../../core/theme/app_icons.dart';

/// Adds a client, edits the client with [clientId], or adds a new member
/// to the family headed by [familyHeadId].
class ClientFormScreen extends ConsumerWidget {
  const ClientFormScreen({
    super.key,
    this.clientId,
    this.familyHeadId,
    this.returnNewId = false,
    this.prefill,
  });

  final String? clientId;
  final String? familyHeadId;

  /// Details to start a new client with, e.g. read from a scanned policy.
  final ClientPrefill? prefill;

  /// Adding a client from inside another form (e.g. a policy's proposer):
  /// saving returns the new client's id to that form instead of opening
  /// the client's page.
  final bool returnNewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = clientId == null
        ? l10n.clientFormAddTitle
        : l10n.clientFormEditTitle;
    final clients = ref.watch(clientsProvider);
    // Kept loading so delete can check for policies (Riverpod pauses
    // providers nobody watches).
    ref.watch(policiesProvider);

    Widget message(Widget body) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );

    if (clients.isLoading) {
      return message(const Center(child: CircularProgressIndicator()));
    }
    if (clients.hasError) {
      return message(
        ErrorState(onRetry: () => ref..invalidate(clientsProvider)),
      );
    }

    final all = clients.requireValue;
    Client? find(String? id) => all.where((c) => c.id == id).firstOrNull;

    final initial = find(clientId);
    if (clientId != null && initial == null) {
      return message(Center(child: Text(l10n.clientNotFound)));
    }

    return _ClientForm(
      key: ValueKey(clientId),
      title: title,
      initial: initial,
      // Also when editing a member, so "Use the head's number" is offered.
      familyHead: find(familyHeadId ?? initial?.familyHeadId),
      returnNewId: returnNewId,
      prefill: clientId == null ? prefill : null,
    );
  }
}

class _ClientForm extends ConsumerStatefulWidget {
  const _ClientForm({
    super.key,
    required this.title,
    this.initial,
    this.familyHead,
    this.returnNewId = false,
    this.prefill,
  });

  final String title;
  final Client? initial;
  final Client? familyHead;
  final bool returnNewId;
  final ClientPrefill? prefill;

  @override
  ConsumerState<_ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends ConsumerState<_ClientForm> {
  final _formKey = GlobalKey<FormState>();
  late final Client? _initial = widget.initial;
  late final ClientPrefill? _prefill = widget.prefill;

  late final _name = TextEditingController(
    text: _initial?.name ?? _prefill?.name,
  );
  // Only the 10 digits are typed; "+91" is shown as a prefix.
  late final _mobile = TextEditingController(
    text: (_initial?.mobile ?? _prefill?.mobile)?.substring(3),
  );
  late final _dateOfBirth = TextEditingController(
    text: switch (_initial?.dateOfBirth ?? _prefill?.dateOfBirth) {
      final date? => formatDate(date),
      null => null,
    },
  );
  late final _remarks = TextEditingController(text: _initial?.remarks);
  late final _fatherName = TextEditingController(text: _initial?.fatherName);
  late final _motherName = TextEditingController(text: _initial?.motherName);
  late final _spouseName = TextEditingController(text: _initial?.spouseName);
  late final _wedding = TextEditingController(
    text: _initial?.weddingAnniversary == null
        ? null
        : formatDate(_initial!.weddingAnniversary!),
  );
  late final _email = TextEditingController(
    text: _initial?.email ?? _prefill?.email,
  );
  late final _address = TextEditingController(
    text: _initial?.address ?? _prefill?.address,
  );
  late final _city = TextEditingController(
    text: _initial?.city ?? _prefill?.city,
  );
  late final _pinCode = TextEditingController(
    text: _initial?.pinCode ?? _prefill?.pinCode,
  );
  late final _occupation = TextEditingController(text: _initial?.occupation);
  late final _income = TextEditingController(
    text: _initial?.annualIncomePaise == null
        ? null
        : '${_initial!.annualIncomePaise! ~/ 100}',
  );
  // Saved PAN/Aadhaar are never put back into a text field, so the full
  // number isn't shown again; "Change" starts a fresh, empty field.
  final _pan = TextEditingController();
  final _aadhaar = TextEditingController();

  FamilyRelation? _relation;
  late Gender? _gender = _initial?.gender ?? _prefill?.gender;
  late String? _clientClass = _initial?.clientClass;
  bool _consent = false;
  late bool _showMore =
      [
        _prefill?.email,
        _prefill?.address,
        _prefill?.city,
        _prefill?.pinCode,
      ].any((value) => value != null) ||
      _initial != null &&
          [
            _initial.fatherName,
            _initial.motherName,
            _initial.spouseName,
            _initial.weddingAnniversary,
            _initial.email,
            _initial.address,
            _initial.city,
            _initial.pinCode,
            _initial.occupation,
            _initial.annualIncomePaise,
            _initial.pan,
            _initial.aadhaar,
          ].any((value) => value != null);
  late bool _editingPan = _initial?.pan == null;
  late bool _editingAadhaar = _initial?.aadhaar == null;
  bool _saving = false;

  bool get _isEditing => _initial != null;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _mobile,
      _dateOfBirth,
      _remarks,
      _fatherName,
      _motherName,
      _spouseName,
      _wedding,
      _email,
      _address,
      _city,
      _pinCode,
      _occupation,
      _income,
      _pan,
      _aadhaar,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Client _buildClient() {
    final pan = cleanOptional(_pan.text);
    final aadhaar = cleanOptional(_aadhaar.text);
    final income = cleanOptional(_income.text);

    return Client(
      id: _initial?.id,
      name: _name.text.trim(),
      mobile: normalizeMobile(_mobile.text)!,
      dateOfBirth: parseIndianDate(_dateOfBirth.text)!,
      consentAt: _initial?.consentAt ?? DateTime.now().toUtc(),
      gender: _gender,
      clientClass: _clientClass,
      remarks: cleanOptional(_remarks.text),
      fatherName: cleanOptional(_fatherName.text),
      motherName: cleanOptional(_motherName.text),
      spouseName: cleanOptional(_spouseName.text),
      weddingAnniversary: parseIndianDate(_wedding.text),
      email: cleanOptional(_email.text),
      address: cleanOptional(_address.text),
      city: cleanOptional(_city.text),
      pinCode: cleanOptional(_pinCode.text),
      occupation: cleanOptional(_occupation.text),
      annualIncomePaise: income == null ? null : int.parse(income) * 100,
      pan: _editingPan
          ? (pan == null ? null : normalizePan(pan))
          : _initial!.pan,
      aadhaar: _editingAadhaar
          ? (aadhaar == null ? null : normalizeAadhaar(aadhaar))
          : _initial!.aadhaar,
      familyHeadId: _initial?.familyHeadId ?? widget.familyHead?.id,
      relation: _initial?.relation ?? _relation,
    );
  }

  Future<void> _save() async {
    if (!validateAndShowFirstError(_formKey)) return;
    final client = _buildClient();
    final opensDetails =
        !_isEditing && widget.familyHead == null && !widget.returnNewId;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    await _run((repository) async {
      final id = await repository.save(client);
      // From inside another form the new name filling its field is the
      // feedback; a message there would cover that form's Save button.
      if (!widget.returnNewId) {
        showSuccess(
          messenger,
          _isEditing ? l10n.savedClient : l10n.savedClientNew(client.name),
        );
      }
      if (!mounted) return;
      // A brand-new client opens on their details; edits and new family
      // members go back to the screen they came from (with the new id, for
      // forms that asked for it).
      if (opensDetails) {
        context.pushReplacement(AppRoutes.clientDetails(id));
      } else {
        context.pop(id);
      }
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final client = _initial!;

    final isFamilyHead = !canDeleteClient(
      client,
      ref.read(clientsProvider).value ?? [],
    );
    final hasPolicies = policiesOfClient(
      ref.read(policiesProvider).value ?? [],
      client.id!,
    ).isNotEmpty;
    if (isFamilyHead || hasPolicies) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            isFamilyHead
                ? l10n.clientFormDeleteBlocked(client.name)
                : l10n.clientFormDeleteHasPolicies(client.name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.actionOk),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clientFormDeleteTitle),
        content: Text(l10n.clientFormDeleteMessage(client.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _run((repository) async {
      await repository.delete(client.id!);
      if (mounted) context.go(AppRoutes.clients);
    });
  }

  /// Runs a save/delete, or shows an error and keeps the form open.
  Future<void> _run(Future<void> Function(ClientsRepository) action) async {
    setState(() => _saving = true);
    try {
      await action(await ref.read(clientsRepositoryProvider.future));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorNoConnection)),
      );
    }
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? AppLocalizations.of(context).validationRequired
      : null;

  /// Runs [check] only when something was typed (for optional fields).
  String? Function(String?) _optional(
    bool Function(String) check,
    String error,
  ) {
    return (value) {
      final text = value?.trim() ?? '';
      return text.isEmpty || check(text) ? null : error;
    };
  }

  /// Optional; when typed it must be a real date, not in the future.
  String? _validateWedding(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final date = parseIndianDate(text);
    return date == null || date.isAfter(todayInIndia())
        ? AppLocalizations.of(context).clientFormWeddingInvalid
        : null;
  }

  String? _validateDateOfBirth(String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.isEmpty) return l10n.validationRequired;
    final date = parseIndianDate(value);
    return date != null && isValidDateOfBirth(date, todayInIndia())
        ? null
        : l10n.clientFormDobInvalid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final head = widget.familyHead;
    final today = todayInIndia();
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.clientFormDelete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(AppIcons.deleteOutline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: l10n.clientFormBasic,
                icon: AppIcons.personOutline,
                color: AppColors.people,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (head != null && !_isEditing) ...[
                      Text(
                        l10n.clientFormJoiningFamily(head.name),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      gap,
                    ],
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l10n.clientFormName,
                      ),
                      textCapitalization: TextCapitalization.words,
                      maxLength: 100,
                      validator: _required,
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
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if (_required(value) != null) return _required(value);
                        return normalizeMobile(value!) == null
                            ? l10n.clientFormMobileInvalid
                            : null;
                      },
                    ),
                    // A child or a parent often shares the head's phone.
                    if (head != null &&
                        _mobile.text != head.mobile.substring(3))
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ActionChip(
                          avatar: const Icon(AppIcons.phoneOutlined, size: 18),
                          label: Text(
                            l10n.clientFormUseHeadMobile(
                              head.name,
                              formatMobile(head.mobile),
                            ),
                          ),
                          onPressed: () => setState(
                            () => _mobile.text = head.mobile.substring(3),
                          ),
                        ),
                      ),
                    gap,
                    DateFormField(
                      controller: _dateOfBirth,
                      labelText: l10n.clientFormDob,
                      hintText: l10n.clientFormDobHint,
                      pickerTooltip: l10n.clientFormDobPick,
                      firstDate: DateTime(today.year - maxClientAge),
                      lastDate: DateTime(today.year, today.month, today.day),
                      validator: _validateDateOfBirth,
                    ),
                    gap,
                    _GenderField(
                      value: _gender,
                      onChanged: (gender) => setState(() => _gender = gender),
                    ),
                    if (head != null && !_isEditing) ...[
                      gap,
                      DropdownButtonFormField<FamilyRelation>(
                        initialValue: _relation,
                        decoration: InputDecoration(
                          labelText: l10n.clientFormRelation(head.name),
                        ),
                        items: [
                          for (final relation in FamilyRelation.values)
                            DropdownMenuItem(
                              value: relation,
                              child: Text(relation.label(l10n)),
                            ),
                        ],
                        onChanged: (value) => setState(() => _relation = value),
                      ),
                    ],
                  ],
                ),
              ),
              SectionCard(
                title: l10n.clientFormRanking,
                icon: AppIcons.starOutline,
                color: AppColors.gold,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.clientFormClass,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final clientClass in clientClasses)
                          ChoiceChip(
                            label: Text(clientClass.name),
                            selected: _clientClass == clientClass.id,
                            selectedColor: Tone.of(
                              context,
                              clientClass.color,
                            ).container,
                            // Tapping the selected class again clears it.
                            onSelected: (selected) => setState(
                              () => _clientClass = selected
                                  ? clientClass.id
                                  : null,
                            ),
                          ),
                      ],
                    ),
                    gap,
                    TextFormField(
                      controller: _remarks,
                      decoration: InputDecoration(
                        labelText: l10n.clientFormRemarks,
                        hintText: l10n.clientFormRemarksHint,
                        alignLabelWithHint: true,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 2,
                      maxLines: 5,
                      maxLength: 1000,
                    ),
                  ],
                ),
              ),
              if (!_showMore)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showMore = true),
                    icon: const Icon(AppIcons.expandMore),
                    label: Text(l10n.clientFormMoreDetails),
                  ),
                )
              else ...[
                SectionCard(
                  title: l10n.clientDetailsRelatives,
                  icon: AppIcons.diversity3Outlined,
                  color: AppColors.family,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (controller, label) in [
                        (_fatherName, l10n.clientFormFatherName),
                        (_motherName, l10n.clientFormMotherName),
                        (_spouseName, l10n.clientFormSpouseName),
                      ])
                        TextFormField(
                          controller: controller,
                          decoration: InputDecoration(labelText: label),
                          textCapitalization: TextCapitalization.words,
                          maxLength: 100,
                        ),
                      // For a greeting on Home on the day.
                      DateFormField(
                        controller: _wedding,
                        labelText: l10n.clientFormWedding,
                        hintText: l10n.clientFormDobHint,
                        pickerTooltip: l10n.clientFormWeddingPick,
                        firstDate: DateTime(today.year - maxClientAge),
                        lastDate: DateTime(today.year, today.month, today.day),
                        validator: _validateWedding,
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: l10n.clientDetailsContact,
                  icon: AppIcons.homeOutlined,
                  color: AppColors.info,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _email,
                        decoration: InputDecoration(
                          labelText: l10n.clientFormEmail,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        maxLength: 100,
                        validator: _optional(
                          isValidEmail,
                          l10n.clientFormEmailInvalid,
                        ),
                      ),
                      TextFormField(
                        controller: _address,
                        decoration: InputDecoration(
                          labelText: l10n.clientFormAddress,
                        ),
                        textCapitalization: TextCapitalization.words,
                        maxLength: 200,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _city,
                              decoration: InputDecoration(
                                labelText: l10n.clientFormCity,
                              ),
                              textCapitalization: TextCapitalization.words,
                              maxLength: 60,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pinCode,
                              decoration: InputDecoration(
                                labelText: l10n.clientFormPinCode,
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              maxLength: 6,
                              validator: _optional(
                                isValidPinCode,
                                l10n.clientFormPinCodeInvalid,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: l10n.clientDetailsWork,
                  icon: AppIcons.workOutline,
                  color: AppColors.money,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _occupation,
                        decoration: InputDecoration(
                          labelText: l10n.clientFormOccupation,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 60,
                      ),
                      TextFormField(
                        controller: _income,
                        decoration: InputDecoration(
                          labelText: l10n.clientFormIncome,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: l10n.clientDetailsIds,
                  icon: AppIcons.badgeOutlined,
                  color: AppColors.neutral,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SensitiveField(
                        label: l10n.clientFormPan,
                        controller: _pan,
                        editing: _editingPan,
                        masked: _initial?.pan == null
                            ? null
                            : maskPan(_initial!.pan!),
                        onChange: () => setState(() => _editingPan = true),
                        capitalization: TextCapitalization.characters,
                        maxLength: 10,
                        validator: _optional(
                          (text) => normalizePan(text) != null,
                          l10n.clientFormPanInvalid,
                        ),
                      ),
                      gap,
                      _SensitiveField(
                        label: l10n.clientFormAadhaar,
                        controller: _aadhaar,
                        editing: _editingAadhaar,
                        masked: _initial?.aadhaar == null
                            ? null
                            : maskAadhaar(_initial!.aadhaar!),
                        onChange: () => setState(() => _editingAadhaar = true),
                        keyboardType: TextInputType.number,
                        maxLength: 14,
                        validator: _optional(
                          (text) => normalizeAadhaar(text) != null,
                          l10n.clientFormAadhaarInvalid,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_isEditing)
                Text(
                  l10n.clientFormConsentRecorded(
                    formatDate(_initial!.consentAt),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                FormField<bool>(
                  validator: (_) =>
                      _consent ? null : l10n.clientFormConsentRequired,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        value: _consent,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(l10n.clientFormConsent),
                        onChanged: (value) {
                          setState(() => _consent = value ?? false);
                          field.didChange(value);
                        },
                      ),
                      if (field.errorText != null)
                        Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.actionSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Male / Female / Other; required.
class _GenderField extends StatelessWidget {
  const _GenderField({required this.value, required this.onChanged});

  final Gender? value;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FormField<Gender>(
      validator: (_) => value == null ? l10n.clientFormGenderRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.clientFormGender, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final gender in Gender.values)
                ChoiceChip(
                  label: Text(gender.label(l10n)),
                  selected: value == gender,
                  onSelected: (_) {
                    onChanged(gender);
                    field.didChange(gender);
                  },
                ),
            ],
          ),
          if (field.errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                field.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// PAN/Aadhaar: shows only the masked saved value, with "Change" to type a
/// new one (leaving the new field empty removes the number).
class _SensitiveField extends StatelessWidget {
  const _SensitiveField({
    required this.label,
    required this.controller,
    required this.editing,
    required this.masked,
    required this.onChange,
    required this.maxLength,
    required this.validator,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final bool editing;
  final String? masked;
  final VoidCallback onChange;
  final int maxLength;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    if (!editing && masked != null) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: TextButton(
            onPressed: onChange,
            child: Text(AppLocalizations.of(context).clientFormChange),
          ),
        ),
        child: Text(masked!),
      );
    }
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      maxLength: maxLength,
      autocorrect: false,
      enableSuggestions: false,
      validator: validator,
    );
  }
}
