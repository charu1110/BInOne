import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/family_rules.dart';
import 'client_labels.dart';
import '../../../core/theme/app_icons.dart';

enum _MemberAction { changeRelation, makeHead, remove }

/// The family card on a client's details screen: who is in the family and
/// buttons to add, re-link or remove members.
class FamilySection extends ConsumerWidget {
  const FamilySection({super.key, required this.client, required this.all});

  final Client client;
  final List<Client> all;

  /// Saves changed clients, showing an error if the save fails.
  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    List<Client> changed,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).errorNoConnection;
    try {
      final repository = await ref.read(clientsRepositoryProvider.future);
      await repository.saveAll(changed);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _addMember(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final headId = headIdForNewMember(client);
    final head = all.firstWhere((c) => c.id == headId);
    final options = familyJoinOptions(all, headId);

    // 'new' = add a new client; a JoinOption = bring in that client.
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _JoinPicker(options: options),
    );
    if (!context.mounted || choice == null) return;

    if (choice == 'new') {
      await context.push(AppRoutes.clientAddToFamily(headId));
      return;
    }
    final option = choice as JoinOption;
    final member = option.client;
    if (option.kind == JoinKind.move) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.familyMoveTitle(member.name)),
          content: Text(
            l10n.familyMoveMessage(
              member.name,
              option.currentHead!.name,
              head.name,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.familyMoveAction),
            ),
          ],
        ),
      );
      if (!context.mounted || ok != true) return;
    }
    final relation = await _askRelation(context, member, head);
    if (!context.mounted || relation == null) return;
    await _save(context, ref, [
      member.withFamily(headId: headId, relation: relation.value),
    ]);
  }

  Future<void> _onMemberAction(
    BuildContext context,
    WidgetRef ref,
    Family family,
    Client member,
    _MemberAction action,
  ) async {
    switch (action) {
      case _MemberAction.changeRelation:
        final relation = await _askRelation(context, member, family.head);
        if (!context.mounted || relation == null) return;
        await _save(context, ref, [
          member.withFamily(headId: family.head.id, relation: relation.value),
        ]);
      case _MemberAction.makeHead:
        await _save(context, ref, makeHead(family, member));
      case _MemberAction.remove:
        await _save(context, ref, [member.withFamily(headId: null)]);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final family = familyOf(client, all);

    return SectionCard(
      title: l10n.familyTitle,
      icon: AppIcons.familyRestroom,
      color: AppColors.family,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (family == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(l10n.familyNone),
            )
          else
            for (final person in family.everyone)
              ListTile(
                contentPadding: EdgeInsets.zero,
                selected: person.id == client.id,
                selectedColor: AppColors.family,
                leading: NameAvatar(name: person.name, radius: 18),
                title: Text(
                  person.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  person.id == family.head.id
                      ? l10n.familyHead
                      : person.relation?.label(l10n) ??
                            l10n.familyRelationNotSet,
                ),
                onTap: person.id == client.id
                    ? null
                    : () => context.push(AppRoutes.clientDetails(person.id!)),
                trailing: person.id == family.head.id
                    ? null
                    : PopupMenuButton<_MemberAction>(
                        onSelected: (action) => _onMemberAction(
                          context,
                          ref,
                          family,
                          person,
                          action,
                        ),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: _MemberAction.changeRelation,
                            child: Text(l10n.familyChangeRelation),
                          ),
                          PopupMenuItem(
                            value: _MemberAction.makeHead,
                            child: Text(l10n.familyMakeHead),
                          ),
                          PopupMenuItem(
                            value: _MemberAction.remove,
                            child: Text(l10n.familyRemove),
                          ),
                        ],
                      ),
              ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _addMember(context, ref),
            icon: const Icon(AppIcons.groupAddOutlined),
            label: Text(l10n.familyAddMember),
          ),
        ],
      ),
    );
  }
}

/// Asks how [member] is related to [head]. Returns null if cancelled, or a
/// record whose value is null when the agent chose "Skip".
Future<({FamilyRelation? value})?> _askRelation(
  BuildContext context,
  Client member,
  Client head,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<({FamilyRelation? value})>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.familyRelationTitle(member.name, head.name)),
      children: [
        for (final relation in FamilyRelation.values)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, (value: relation)),
            child: Text(relation.label(l10n)),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, (value: null)),
          child: Text(l10n.familyRelationSkip),
        ),
      ],
    ),
  );
}

/// "Add a new client", then every other client with a search box: free ones
/// first, members of other families (to move), heads of other families
/// greyed out. Returns 'new' or the picked [JoinOption].
class _JoinPicker extends StatefulWidget {
  const _JoinPicker({required this.options});

  final List<JoinOption> options;

  @override
  State<_JoinPicker> createState() => _JoinPickerState();
}

class _JoinPickerState extends State<_JoinPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final option in widget.options)
        if (query.isEmpty ||
            option.client.name.toLowerCase().contains(query) ||
            option.client.mobile.contains(query))
          option,
    ];

    String? subtitle(JoinOption option) => switch (option.kind) {
      JoinKind.free => null,
      JoinKind.move => l10n.familyNowIn(option.currentHead!.name),
      JoinKind.blocked => l10n.familyHeadElsewhere,
    };

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.personAddAlt),
                title: Text(l10n.familyAddNew),
                onTap: () => Navigator.pop(context, 'new'),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.familyChooseExisting,
                    prefixIcon: const Icon(AppIcons.search),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Flexible(
                child: shown.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.familyNoMatch),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final option in shown)
                            ListTile(
                              enabled: option.kind != JoinKind.blocked,
                              leading: NameAvatar(
                                name: option.client.name,
                                radius: 18,
                              ),
                              title: Text(option.client.name),
                              subtitle: switch (subtitle(option)) {
                                null => null,
                                final text => Text(text),
                              },
                              onTap: () => Navigator.pop(context, option),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
