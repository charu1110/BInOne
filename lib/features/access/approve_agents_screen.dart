import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/success_snackbar.dart';
import 'access_repository.dart';
import '../../core/theme/app_icons.dart';

/// For the owner (admins): who is waiting to be let in, who is approved,
/// and adding someone by their Gmail address or mobile number.
class ApproveAgentsScreen extends ConsumerStatefulWidget {
  const ApproveAgentsScreen({super.key});

  @override
  ConsumerState<ApproveAgentsScreen> createState() =>
      _ApproveAgentsScreenState();
}

class _ApproveAgentsScreenState extends ConsumerState<ApproveAgentsScreen> {
  final _add = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      showSuccess(messenger, done);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }

  Future<void> _addTyped() async {
    final l10n = AppLocalizations.of(context);
    final id = normalizeInviteId(_add.text);
    if (id == null) {
      setState(() => _error = l10n.approveInvalid);
      return;
    }
    setState(() => _error = null);
    _add.clear();
    await _run(
      () => ref.read(accessRepositoryProvider).approve(id),
      l10n.approveDone,
    );
  }

  Future<void> _remove(String id) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.approveRemoveTitle),
        content: Text(l10n.approveRemoveMessage(_show(id))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionRemove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => ref.read(accessRepositoryProvider).removeInvite(id),
      l10n.approveRemoved,
    );
  }

  static String _show(String id) =>
      id.startsWith('+91') ? formatMobile(id) : id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repository = ref.watch(accessRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.approveTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.approveHelp),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final requests =
                  ref.watch(accessRequestsProvider).value ??
                  const <AccessRequest>[];
              return SectionCard(
                title: l10n.approveWaiting(requests.length),
                icon: AppIcons.hourglassTop,
                color: AppColors.warning,
                child: requests.isEmpty
                    ? Text(l10n.approveNobodyWaiting)
                    : Column(
                        children: [
                          for (final r in requests)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(r.name ?? _show(r.inviteId)),
                              subtitle: Text(
                                [
                                  if (r.name != null) _show(r.inviteId),
                                  formatDate(r.requestedAt),
                                ].join(' · '),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: l10n.approveDecline,
                                    icon: const Icon(AppIcons.close),
                                    onPressed: () => _run(
                                      () => repository.decline(r.uid),
                                      l10n.approveDeclined,
                                    ),
                                  ),
                                  FilledButton(
                                    onPressed: () => _run(
                                      () => repository.approve(
                                        r.inviteId,
                                        requestUid: r.uid,
                                      ),
                                      l10n.approveDone,
                                    ),
                                    child: Text(l10n.approveApprove),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              );
            },
          ),
          SectionCard(
            title: l10n.approveAddTitle,
            icon: AppIcons.personAddAlt,
            color: AppColors.info,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _add,
                  decoration: InputDecoration(
                    labelText: l10n.approveAddLabel,
                    errorText: _error,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onSubmitted: (_) => _addTyped(),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: _addTyped,
                  child: Text(l10n.approveApprove),
                ),
              ],
            ),
          ),
          Builder(
            builder: (context) {
              final invites =
                  ref.watch(invitesProvider).value ?? const <String>[];
              return SectionCard(
                title: l10n.approveApproved(invites.length),
                icon: AppIcons.verifiedUserOutlined,
                color: AppColors.success,
                child: Column(
                  children: [
                    for (final id in invites)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_show(id)),
                        trailing: IconButton(
                          tooltip: l10n.actionRemove,
                          icon: const Icon(AppIcons.personRemoveOutlined),
                          onPressed: () => _remove(id),
                        ),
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
