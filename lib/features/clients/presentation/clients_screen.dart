import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../codes/data/codes_repository.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/presentation/code_labels.dart';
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
    final hasClients = clients.value?.isNotEmpty ?? false;

    Widget body;
    if (codes.isLoading || clients.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (codes.hasError || clients.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(codesProvider)
          ..invalidate(clientsProvider),
      );
    } else if (codes.requireValue.isEmpty) {
      // Every client must sit under a code, so codes come first.
      body = EmptyState(
        icon: Icons.badge_outlined,
        title: l10n.clientsNeedCodeTitle,
        message: l10n.clientsNeedCodeMessage,
        actionLabel: l10n.codesAdd,
        onAction: () => context.go(AppRoutes.codesAdd),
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
  const _ClientsList({required this.clients, required this.codes});

  final List<Client> clients;
  final List<AgencyCode> codes;

  @override
  State<_ClientsList> createState() => _ClientsListState();
}

class _ClientsListState extends State<_ClientsList> {
  String _query = '';
  String? _codeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A deleted code can't stay selected as a filter.
    final codeId = widget.codes.any((c) => c.id == _codeId) ? _codeId : null;
    final shown = searchClients(widget.clients, query: _query, codeId: codeId);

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
        if (widget.codes.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.clientsAllCodes),
                  selected: codeId == null,
                  onSelected: (_) => setState(() => _codeId = null),
                ),
                for (final code in widget.codes) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(code.shortLabel(l10n)),
                    selected: codeId == code.id,
                    onSelected: (_) => setState(() => _codeId = code.id),
                  ),
                ],
              ],
            ),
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

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client, required this.all});

  final Client client;
  final List<Client> all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final family = familyOf(client, all);

    return ListTile(
      leading: CircleAvatar(child: Text(client.name.characters.first)),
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
