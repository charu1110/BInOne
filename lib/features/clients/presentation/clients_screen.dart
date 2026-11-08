import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/client_classes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../codes/data/codes_repository.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/presentation/code_labels.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy.dart';
import '../../policies/domain/policy_rules.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_rules.dart';
import '../domain/family_rules.dart';

class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    final clients = ref.watch(clientsProvider);
    final policies = ref.watch(policiesProvider);
    final hasClients = clients.value?.isNotEmpty ?? false;

    Widget body;
    if (codes.isLoading || clients.isLoading || policies.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (codes.hasError || clients.hasError || policies.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(codesProvider)
          ..invalidate(clientsProvider)
          ..invalidate(policiesProvider),
      );
    } else if (!hasClients) {
      body = EmptyState(
        icon: Icons.people_outline,
        title: l10n.clientsEmptyTitle,
        message: l10n.clientsEmptyMessage,
        actionLabel: l10n.clientsAdd,
        onAction: () => context.push(AppRoutes.clientsAdd),
      );
    } else {
      body = _ClientsList(
        clients: clients.requireValue,
        codes: codes.requireValue,
        policies: policies.requireValue,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navClients)),
      floatingActionButton: hasClients
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.clientsAdd),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l10n.clientsAdd),
            )
          : null,
      body: body,
    );
  }
}

class _ClientsList extends StatefulWidget {
  const _ClientsList({
    required this.clients,
    required this.codes,
    required this.policies,
  });

  final List<Client> clients;
  final List<AgencyCode> codes;

  /// A client's sources (codes / online / other agent) come from these.
  final List<Policy> policies;

  @override
  State<_ClientsList> createState() => _ClientsListState();
}

class _ClientsListState extends State<_ClientsList> {
  String _query = '';

  /// `code:<id>`, `online` or `otherAgent`; null for all sources.
  String? _source;
  String? _clientClass;

  /// Clients with a policy from the selected source, or null for everyone.
  Set<String>? _clientIdsFor(String? source) {
    if (source == null) return null;
    return source.startsWith('code:')
        ? clientIdsWithSource(widget.policies, codeId: source.substring(5))
        : clientIdsWithSource(
            widget.policies,
            kind: SourceKind.values.byName(source),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sources = {
      for (final code in widget.codes) 'code:${code.id}': code.shortLabel(l10n),
      SourceKind.online.name: l10n.sourceOnline,
      SourceKind.otherAgent.name: l10n.sourceOtherAgent,
    };
    // A deleted code can't stay selected as a filter.
    final source = sources.containsKey(_source) ? _source : null;
    final shown = searchClients(
      widget.clients,
      query: _query,
      clientClass: _clientClass,
      onlyIds: _clientIdsFor(source),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SearchBar(
            hintText: l10n.clientsSearch,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        _FilterRow(
          allLabel: l10n.clientsAllClasses,
          options: {for (final c in clientClasses) c.id: c.name},
          selected: _clientClass,
          onSelected: (id) => setState(() => _clientClass = id),
        ),
        _FilterRow(
          allLabel: l10n.clientsAllCodes,
          options: sources,
          selected: source,
          onSelected: (key) => setState(() => _source = key),
        ),
        Expanded(
          child: shown.isEmpty
              ? Center(child: Text(l10n.clientsNoMatch))
              : ListView.builder(
                  // Leaves room so the last row isn't hidden behind the button.
                  padding: const EdgeInsets.only(top: 8, bottom: 96),
                  itemCount: shown.length,
                  itemBuilder: (context, index) =>
                      _ClientTile(client: shown[index], all: widget.clients),
                ),
        ),
      ],
    );
  }
}

/// A sideways-scrolling row of chips: "All …" plus one chip per option.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.allLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String allLabel;

  /// id → label.
  final Map<String, String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(allLabel),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final MapEntry(key: id, value: label) in options.entries) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(label),
              selected: selected == id,
              onSelected: (_) => onSelected(id),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client, required this.all});

  final Client client;
  final List<Client> all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final family = familyOf(client, all);
    final clientClass = clientClassById(client.clientClass);

    return ListTile(
      leading: CircleAvatar(child: Text(client.name.characters.first)),
      trailing: clientClass == null ? null : Text(clientClass.name),
      title: Text(client.name),
      subtitle: Text(
        [
          formatMobile(client.mobile),
          if (family != null) l10n.clientFamilyOf(family.head.name),
        ].join(' · '),
      ),
      onTap: () => context.push(AppRoutes.clientDetails(client.id!)),
    );
  }
}
