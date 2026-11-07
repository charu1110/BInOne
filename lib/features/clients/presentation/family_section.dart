import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/family_rules.dart';
import 'client_labels.dart';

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
    final free = clientsFreeToJoin(all, headId);

    // null = add a new client; a Client = join that existing client.
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                leading: const Icon(Icons.person_add_alt),
                title: Text(l10n.familyAddNew),
                onTap: () => Navigator.pop(context, 'new'),
              ),
              const Divider(),
              ListTile(
                title: Text(
                  free.isEmpty
                      ? l10n.familyNoneFree
                      : l10n.familyChooseExisting,
                ),
                enabled: false,
              ),
              for (final other in free)
                ListTile(
                  leading: CircleAvatar(
                    child: Text(other.name.characters.first),
                  ),
                  title: Text(other.name),
                  onTap: () => Navigator.pop(context, other),
                ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || choice == null) return;

    if (choice == 'new') {
      await context.push(AppRoutes.clientAddToFamily(headId));
      return;
    }
    final member = choice as Client;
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
    final theme = Theme.of(context);
    final family = familyOf(client, all);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.familyTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            if (family == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(l10n.familyNone),
              )
            else
              for (final person in family.everyone)
                ListTile(
                  selected: person.id == client.id,
                  title: Text(person.name),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: TextButton.icon(
                onPressed: () => _addMember(context, ref),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.familyAddMember),
              ),
            ),
          ],
        ),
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
