import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_group.dart';
import '../clients/data/clients_repository.dart';
import '../codes/data/codes_repository.dart';
import '../policies/data/policies_repository.dart';
import 'excel_files.dart';
import 'share_file.dart';
import '../../core/theme/app_icons.dart';

/// "Your data": export everything to Excel (the agent's own copy) and
/// import an existing book.
class DataSection extends ConsumerStatefulWidget {
  const DataSection({super.key});

  @override
  ConsumerState<DataSection> createState() => _DataSectionState();
}

class _DataSectionState extends ConsumerState<DataSection> {
  bool _exporting = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final today = todayInIndia();
      final bytes = buildExport(
        l10n,
        clients: ref.read(clientsProvider).value ?? const [],
        policies: ref.read(policiesProvider).value ?? const [],
        payments: ref.read(paymentsProvider).value ?? const [],
        claims: ref.read(claimsProvider).value ?? const [],
        codes: ref.read(codesProvider).value ?? const [],
        today: today,
      );
      await shareFile(
        bytes,
        'BInOne-${toIsoDate(today)}.xlsx',
        text: l10n.exportShareText,
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Watched so the export has everything loaded.
    ref
      ..watch(clientsProvider)
      ..watch(policiesProvider)
      ..watch(paymentsProvider)
      ..watch(claimsProvider)
      ..watch(codesProvider);

    return SettingsGroup(
      title: l10n.dataTitle,
      children: [
        ListTile(
          leading: const Icon(AppIcons.uploadFileOutlined),
          title: Text(l10n.importTitle),
          subtitle: Text(l10n.quickAddImportHelp),
          trailing: const Icon(AppIcons.chevronRight),
          onTap: () => context.push(AppRoutes.importBook),
        ),
        ListTile(
          leading: const Icon(AppIcons.downloadOutlined),
          title: Text(l10n.exportButton),
          subtitle: Text(l10n.exportHelp),
          trailing: _exporting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: _exporting ? null : _export,
        ),
      ],
    );
  }
}
