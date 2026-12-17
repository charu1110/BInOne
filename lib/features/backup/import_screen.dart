import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/success_snackbar.dart';
import '../clients/data/clients_repository.dart';
import '../codes/data/codes_repository.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy.dart';
import '../policies/presentation/policy_labels.dart';
import '../policies/presentation/source_picker.dart';
import 'excel_files.dart';
import 'import_rules.dart';
import 'share_file.dart';
import '../../core/theme/app_icons.dart';

/// Brings an agent's existing book in from Excel: get the template, fill it
/// (or paste into it), pick it, check the preview, import.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  List<List<Object?>>? _rows;
  String? _fileName;
  PolicySource? _fallback;
  bool _consent = false;
  bool _busy = false;

  Future<void> _shareTemplate() async {
    final l10n = AppLocalizations.of(context);
    await shareFile(
      buildImportTemplate(l10n),
      'BInOne-import-template.xlsx',
      text: l10n.importTemplateShareText,
    );
  }

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    if (files.isEmpty) return;
    try {
      final rows = readExcelRows(await files.first.readAsBytes());
      setState(() {
        _rows = rows;
        _fileName = files.first.name;
      });
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importUnreadable)));
    }
  }

  Future<void> _chooseFallback() async {
    final codes = ref.read(codesProvider).value ?? const [];
    final source = await showSourcePicker(context, codes: codes);
    if (source != null) setState(() => _fallback = source);
  }

  Future<void> _import(ImportPlan plan) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final clients = await ref.read(clientsRepositoryProvider.future);
      final policies = await ref.read(policiesRepositoryProvider.future);
      final newIds = <String>[];
      for (final client in plan.newClients) {
        newIds.add(await clients.save(client));
      }
      for (final policy in plan.policies) {
        final clientId = policy.clientId.startsWith(newClientPrefix)
            ? newIds[int.parse(
                policy.clientId.substring(newClientPrefix.length),
              )]
            : policy.clientId;
        await policies.save(policy.copyWith(clientId: clientId));
      }
      showSuccess(
        messenger,
        l10n.importDone(plan.policies.length, plan.newClients.length),
      );
      if (mounted) context.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
      if (mounted) setState(() => _busy = false);
    }
  }

  String _problem(AppLocalizations l10n, RowProblem problem) =>
      switch (problem) {
        RowProblem.missingName => l10n.importProblemName,
        RowProblem.badMobile => l10n.clientFormMobileInvalid,
        RowProblem.badDateOfBirth => l10n.importProblemDob,
        RowProblem.missingCompany => l10n.importProblemCompany,
        RowProblem.missingNumber => l10n.importProblemNumber,
        RowProblem.badType => l10n.importProblemType,
        RowProblem.badStartDate => l10n.importProblemStart,
        RowProblem.badPremium => l10n.importProblemPremium,
        RowProblem.badMode => l10n.importProblemMode,
        RowProblem.badTerm => l10n.policyFormYearsInvalid,
        RowProblem.badCover => l10n.policyFormAmountInvalid,
        RowProblem.badPaidUpTo => l10n.importProblemPaidUpTo,
        RowProblem.badVehicleNumber => l10n.motorRegistrationInvalid,
        RowProblem.duplicateNumber => l10n.importProblemDuplicate,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final codes = ref.watch(codesProvider).value ?? const [];
    final clients = ref.watch(clientsProvider).value ?? const [];
    final policies = ref.watch(policiesProvider).value ?? const [];
    final fallback =
        _fallback ??
        (codes.isEmpty
            ? const PolicySource.online()
            : PolicySource.myCode(codes.first.id!));
    final rows = _rows;
    final plan = rows == null
        ? null
        : planImport(
            rows,
            existingClients: clients,
            existingPolicies: policies,
            codes: codes,
            fallbackSource: fallback,
            today: todayInIndia(),
          );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: l10n.importStep1,
            icon: AppIcons.downloadOutlined,
            color: AppColors.info,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.importStep1Help),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _shareTemplate,
                  icon: const Icon(AppIcons.tableViewOutlined),
                  label: Text(l10n.importGetTemplate),
                ),
              ],
            ),
          ),
          SectionCard(
            title: l10n.importStep2,
            icon: AppIcons.uploadFileOutlined,
            color: AppColors.money,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_fileName ?? l10n.importStep2Help),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(AppIcons.folderOpen),
                  label: Text(l10n.importChooseFile),
                ),
              ],
            ),
          ),
          if (plan != null)
            SectionCard(
              title: l10n.importStep3,
              icon: AppIcons.factCheckOutlined,
              color: plan.canImport ? AppColors.success : AppColors.danger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (plan.missingColumns.isNotEmpty)
                    Text(
                      l10n.importMissingColumns(
                        plan.missingColumns.map((c) => c.header).join(', '),
                      ),
                      style: TextStyle(color: theme.colorScheme.error),
                    )
                  else ...[
                    Text(
                      l10n.importSummary(
                        plan.policies.length,
                        plan.newClients.length,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (plan.issues.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.importIssues(plan.issues.length),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      for (final issue in plan.issues.take(20))
                        Text(
                          l10n.importIssueLine(
                            issue.rowNumber,
                            _problem(l10n, issue.problem),
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.importFallback),
                      subtitle: Text(fallback.label(l10n, codes)),
                      trailing: TextButton(
                        onPressed: _chooseFallback,
                        child: Text(l10n.clientFormChange),
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _consent,
                      onChanged: (value) =>
                          setState(() => _consent = value ?? false),
                      title: Text(l10n.importConsent),
                    ),
                    const SizedBox(height: 8),
                    if (_busy)
                      const LinearProgressIndicator()
                    else
                      FilledButton.icon(
                        onPressed: plan.canImport && _consent
                            ? () => _import(plan)
                            : null,
                        icon: const Icon(AppIcons.playlistAddCheck),
                        label: Text(l10n.importButton(plan.policies.length)),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
