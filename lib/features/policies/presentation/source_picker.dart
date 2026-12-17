import 'package:flutter/material.dart';

import '../../../core/config/online_platforms.dart';
import '../../../l10n/app_localizations.dart';
import '../../clients/domain/client_rules.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/domain/code_rules.dart';
import '../../codes/presentation/code_labels.dart';
import '../domain/policy.dart';
import '../../../core/theme/app_icons.dart';

/// Asks "Who sold this policy?": one of the agent's [codes] (those in
/// [preferredCodeIds] — the client's codes — listed first), online, or
/// another agent. Returns null if dismissed.
Future<PolicySource?> showSourcePicker(
  BuildContext context, {
  required List<AgencyCode> codes,
  List<String> preferredCodeIds = const [],
}) async {
  final l10n = AppLocalizations.of(context);
  final sorted = [
    ...codes.where((c) => preferredCodeIds.contains(c.id)),
    ...codes.where((c) => !preferredCodeIds.contains(c.id)),
  ];

  final choice = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.sourceSheetTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        for (final code in sorted)
          ListTile(
            leading: const Icon(AppIcons.badgeOutlined),
            title: Text(
              code.whose(l10n),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(code.details(l10n)),
            onTap: () => Navigator.pop(context, PolicySource.myCode(code.id!)),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(AppIcons.language),
          title: Text(l10n.sourceOnline),
          subtitle: Text(l10n.sourceSheetOnlineHint),
          onTap: () => Navigator.pop(context, SourceKind.online),
        ),
        ListTile(
          leading: const Icon(AppIcons.personOutline),
          title: Text(l10n.sourceOtherAgent),
          subtitle: Text(l10n.sourceSheetAgentHint),
          onTap: () => Navigator.pop(context, SourceKind.otherAgent),
        ),
      ],
    ),
  );
  if (!context.mounted) return null;

  return switch (choice) {
    PolicySource source => source,
    SourceKind.online => _askOnlinePlatform(context),
    SourceKind.otherAgent => _askOtherAgent(context),
    _ => null,
  };
}

Future<PolicySource?> _askOnlinePlatform(BuildContext context) {
  return showDialog<PolicySource>(
    context: context,
    builder: (context) => const _OnlinePlatformDialog(),
  );
}

// A StatefulWidget so the text field's controller lives until the dialog
// has finished closing (disposing it earlier crashes the closing animation).
class _OnlinePlatformDialog extends StatefulWidget {
  const _OnlinePlatformDialog();

  @override
  State<_OnlinePlatformDialog> createState() => _OnlinePlatformDialogState();
}

class _OnlinePlatformDialogState extends State<_OnlinePlatformDialog> {
  final _platform = TextEditingController();

  @override
  void dispose() {
    _platform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.sourceOnline),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _platform,
              decoration: InputDecoration(labelText: l10n.sourcePlatform),
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final platform in onlinePlatforms)
                  ActionChip(
                    label: Text(platform),
                    onPressed: () => _platform.text = platform,
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            PolicySource.online(platform: cleanOptional(_platform.text)),
          ),
          child: Text(l10n.actionOk),
        ),
      ],
    );
  }
}

Future<PolicySource?> _askOtherAgent(BuildContext context) {
  return showDialog<PolicySource>(
    context: context,
    builder: (context) => const _OtherAgentDialog(),
  );
}

class _OtherAgentDialog extends StatefulWidget {
  const _OtherAgentDialog();

  @override
  State<_OtherAgentDialog> createState() => _OtherAgentDialogState();
}

class _OtherAgentDialogState extends State<_OtherAgentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final phone = cleanOptional(_phone.text);
    Navigator.pop(
      context,
      PolicySource.otherAgent(
        agentName: _name.text.trim(),
        agentPhone: phone == null ? null : normalizeMobile(phone),
        agentCode: cleanOptional(_code.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.sourceOtherAgent),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.sourceAgentName),
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.validationRequired
                    : null,
              ),
              TextFormField(
                controller: _phone,
                decoration: InputDecoration(labelText: l10n.sourceAgentPhone),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  return text.isEmpty || normalizeMobile(text) != null
                      ? null
                      : l10n.clientFormMobileInvalid;
                },
              ),
              TextFormField(
                controller: _code,
                decoration: InputDecoration(labelText: l10n.sourceAgentCode),
                textCapitalization: TextCapitalization.characters,
                maxLength: 40,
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
        FilledButton(onPressed: _submit, child: Text(l10n.actionOk)),
      ],
    );
  }
}
