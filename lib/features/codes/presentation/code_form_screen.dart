import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy_rules.dart';
import '../data/codes_repository.dart';
import '../domain/agency_code.dart';
import '../domain/code_rules.dart';
import 'code_labels.dart';
import 'company_picker.dart';
import '../../../core/theme/app_icons.dart';

/// Adds a new code, or edits the code with [codeId].
class CodeFormScreen extends ConsumerWidget {
  const CodeFormScreen({super.key, this.codeId});

  final String? codeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = codeId == null
        ? l10n.codeFormAddTitle
        : l10n.codeFormEditTitle;

    if (codeId == null) return _CodeForm(title: title);

    return ref
        .watch(codesProvider)
        .when(
          loading: () => Scaffold(
            appBar: AppBar(title: Text(title)),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Scaffold(
            appBar: AppBar(title: Text(title)),
            body: ErrorState(onRetry: () => ref.invalidate(codesProvider)),
          ),
          data: (codes) {
            final code = codes.where((c) => c.id == codeId).firstOrNull;
            if (code == null) {
              return Scaffold(
                appBar: AppBar(title: Text(title)),
                body: Center(child: Text(l10n.codeNotFound)),
              );
            }
            return _CodeForm(
              key: ValueKey(code.id),
              title: title,
              initial: code,
            );
          },
        );
  }
}

class _CodeForm extends ConsumerStatefulWidget {
  const _CodeForm({super.key, required this.title, this.initial});

  final String title;
  final AgencyCode? initial;

  @override
  ConsumerState<_CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends ConsumerState<_CodeForm> {
  final _formKey = GlobalKey<FormState>();
  late final _numberController = TextEditingController(
    text: widget.initial?.codeNumber,
  );
  late final _holderNameController = TextEditingController(
    text: widget.initial?.holderName,
  );
  late final _holderRelationController = TextEditingController(
    text: widget.initial?.holderRelation,
  );
  late final _shortNameController = TextEditingController(
    text: widget.initial?.shortName,
  );
  late final _noteController = TextEditingController(
    text: widget.initial?.note,
  );

  late CompanyChoice? _company = widget.initial == null
      ? null
      : (id: widget.initial!.insurerId, name: widget.initial!.insurerName);
  late CodeType _type = widget.initial?.type ?? CodeType.agent;
  late CodeHolder _holder = widget.initial?.holder ?? CodeHolder.self;
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _numberController.dispose();
    _holderNameController.dispose();
    _holderRelationController.dispose();
    _shortNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!validateAndShowFirstError(_formKey)) return;

    final code = AgencyCode(
      id: widget.initial?.id,
      insurerId: _company!.id,
      insurerName: _company!.name,
      type: _type,
      codeNumber: normalizeCodeNumber(_numberController.text),
      holder: _holder,
      holderName: cleanOptional(_holderNameController.text),
      holderRelation: cleanOptional(_holderRelationController.text),
      shortName: cleanOptional(_shortNameController.text),
      note: cleanOptional(_noteController.text),
    );

    final messenger = ScaffoldMessenger.of(context);
    final saved = AppLocalizations.of(context).savedCode;
    await _run((repository) async {
      await repository.save(code);
      showSuccess(messenger, saved);
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final code = widget.initial!;

    // Policies point to the code they were sold under, so a code in use
    // can't be deleted.
    final int policiesUsingCode;
    try {
      final policies = await ref.read(policiesProvider.future);
      policiesUsingCode = countPoliciesUsingCode(policies, code.id!);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
      }
      return;
    }
    if (!mounted) return;
    if (policiesUsingCode > 0) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l10n.codeFormDeleteBlocked(policiesUsingCode)),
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
        title: Text(l10n.codeFormDeleteTitle),
        content: Text(
          l10n.codeFormDeleteMessage(code.insurerName, code.codeNumber),
        ),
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

    await _run((repository) => repository.delete(code.id!));
  }

  /// Runs a save/delete, then closes the form — or shows an error and stays.
  Future<void> _run(Future<void> Function(CodesRepository) action) async {
    setState(() => _saving = true);
    try {
      final repository = await ref.read(codesRepositoryProvider.future);
      await action(repository);
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorNoConnection)),
      );
    }
  }

  String? _validateNumber(String? value) {
    final l10n = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) return l10n.validationRequired;

    final company = _company;
    if (company != null &&
        isDuplicateCode(
          existing: ref.read(codesProvider).value ?? const [],
          insurerName: company.name,
          codeNumber: value,
          editingId: widget.initial?.id,
        )) {
      return l10n.codeFormDuplicate(company.name);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Keeps the policy list loading while this form is open: Riverpod pauses
    // providers nobody watches, so delete's check would otherwise wait forever.
    ref.watch(policiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.codeFormDelete,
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
              FormField<CompanyChoice>(
                initialValue: _company,
                validator: (value) =>
                    value == null ? l10n.codeFormCompanyRequired : null,
                builder: (field) => InkWell(
                  onTap: () async {
                    final choice = await showCompanyPicker(context);
                    if (choice == null) return;
                    setState(() => _company = choice);
                    field.didChange(choice);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.codeFormCompany,
                      errorText: field.errorText,
                      suffixIcon: const Icon(AppIcons.arrowDropDown),
                    ),
                    isEmpty: field.value == null,
                    child: Text(field.value?.name ?? ''),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.codeFormType,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final type in CodeType.values)
                    ChoiceChip(
                      label: Text(type.label(l10n)),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _numberController,
                decoration: InputDecoration(labelText: l10n.codeFormNumber),
                textCapitalization: TextCapitalization.characters,
                maxLength: 40,
                validator: _validateNumber,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.codeFormHolder,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<CodeHolder>(
                segments: [
                  ButtonSegment(
                    value: CodeHolder.self,
                    label: Text(l10n.codeHolderSelf),
                  ),
                  ButtonSegment(
                    value: CodeHolder.family,
                    label: Text(l10n.codeHolderFamily),
                  ),
                ],
                selected: {_holder},
                onSelectionChanged: (selection) =>
                    setState(() => _holder = selection.single),
              ),
              if (_holder == CodeHolder.family) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _holderNameController,
                  decoration: InputDecoration(
                    labelText: l10n.codeFormHolderName,
                  ),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.validationRequired
                      : null,
                ),
                TextFormField(
                  controller: _holderRelationController,
                  decoration: InputDecoration(
                    labelText: l10n.codeFormHolderRelation,
                  ),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 50,
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _shortNameController,
                decoration: InputDecoration(
                  labelText: l10n.codeFormShortName,
                  hintText: l10n.codeFormShortNameHint,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 40,
              ),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: l10n.codeFormNote,
                  hintText: l10n.codeFormNoteHint,
                ),
                maxLength: 300,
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
