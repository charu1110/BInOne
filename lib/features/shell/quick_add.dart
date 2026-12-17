import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/search_picker.dart';
import '../clients/data/clients_repository.dart';
import '../followups/follow_ups_card.dart';
import '../../core/theme/app_icons.dart';

/// What the + (and Home's shortcut buttons) can start.
enum QuickAction { scan, policy, client, followUp, import }

/// Picker result meaning "a new client first".
const _newClient = '__new__';

/// The one "+" for the whole app: add a policy, a client, a follow-up, or
/// import an existing book.
Future<void> showQuickAdd(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final action = await showModalBottomSheet<QuickAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, icon, color, title, subtitle) in [
            (
              QuickAction.scan,
              AppIcons.documentScannerOutlined,
              AppColors.info,
              l10n.quickAddScan,
              l10n.quickAddScanHelp,
            ),
            (
              QuickAction.policy,
              AppIcons.noteAddOutlined,
              AppColors.life,
              l10n.quickAddPolicy,
              l10n.quickAddPolicyHelp,
            ),
            (
              QuickAction.client,
              AppIcons.personAddAlt,
              AppColors.people,
              l10n.clientsAdd,
              null,
            ),
            (
              QuickAction.followUp,
              AppIcons.phoneCallbackOutlined,
              AppColors.info,
              l10n.quickAddFollowUp,
              l10n.quickAddFollowUpHelp,
            ),
            (
              QuickAction.import,
              AppIcons.uploadFileOutlined,
              AppColors.money,
              l10n.importTitle,
              l10n.quickAddImportHelp,
            ),
          ])
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Tone.of(context, color).container,
                child: Icon(icon, color: Tone.of(context, color).onContainer),
              ),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: subtitle == null ? null : Text(subtitle),
              onTap: () => Navigator.pop(context, value),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  await runQuickAction(context, ref, action);
}

/// Starts [action] — the same from the + and from Home's shortcuts.
Future<void> runQuickAction(
  BuildContext context,
  WidgetRef ref,
  QuickAction action,
) async {
  switch (action) {
    case QuickAction.scan:
      await context.push(AppRoutes.scan);
    case QuickAction.policy:
      final clientId = await _pickClientForPolicy(context, ref);
      if (clientId != null && context.mounted) {
        await context.push(AppRoutes.policyAdd(clientId));
      }
    case QuickAction.client:
      final id = await context.push<String>(AppRoutes.clientNewForResult);
      if (id != null && context.mounted) {
        context.go(AppRoutes.clientDetails(id));
      }
    case QuickAction.followUp:
      await editFollowUp(context, ref);
    case QuickAction.import:
      await context.push(AppRoutes.importBook);
  }
}

/// Every policy belongs to a client: pick one, or add them first.
Future<String?> _pickClientForPolicy(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final clients = [...?ref.read(clientsProvider).value]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  final choice = await showSearchPicker(
    context,
    searchHint: l10n.quickAddWhoseClient,
    items: [for (final c in clients) (id: c.id!, name: c.name)],
    action: (
      id: _newClient,
      label: l10n.clientPickerAddNew,
      icon: AppIcons.personAddAlt,
    ),
  );
  if (choice == null || !context.mounted) return null;
  if (choice.id != _newClient) return choice.id;
  return context.push<String>(AppRoutes.clientNewForResult);
}
