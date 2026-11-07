import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/contact_links.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_state.dart';
import '../../codes/data/codes_repository.dart';
import '../../codes/presentation/code_labels.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_rules.dart';
import 'family_section.dart';

class ClientDetailsScreen extends ConsumerWidget {
  const ClientDetailsScreen({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider);

    return clients.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(onRetry: () => ref.invalidate(clientsProvider)),
      ),
      data: (all) {
        final client = all.where((c) => c.id == clientId).firstOrNull;
        if (client == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.clientNotFound)),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(client.name),
            actions: [
              IconButton(
                tooltip: l10n.clientDetailsEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(AppRoutes.clientEdit(clientId)),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Header(client: client),
              const SizedBox(height: 16),
              _CodesCard(client: client),
              const SizedBox(height: 16),
              _DetailsCard(client: client),
              const SizedBox(height: 16),
              FamilySection(client: client, all: all),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.client});

  final Client client;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).clientDetailsCouldNotOpen;
    bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final age = ageOn(client.dateOfBirth, todayInIndia());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(formatMobile(client.mobile), style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          l10n.clientDetailsAge(age, formatDate(client.dateOfBirth)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _open(context, callUri(client.mobile)),
              icon: const Icon(Icons.call_outlined),
              label: Text(l10n.clientDetailsCall),
            ),
            const SizedBox(width: 12),
            FilledButton.tonalIcon(
              onPressed: () => _open(context, whatsAppUri(client.mobile)),
              icon: const Icon(Icons.chat_outlined),
              label: Text(l10n.clientDetailsWhatsApp),
            ),
          ],
        ),
      ],
    );
  }
}

class _CodesCard extends ConsumerWidget {
  const _CodesCard({required this.client});

  final Client client;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider).value ?? const [];

    return _SectionCard(
      title: l10n.clientDetailsCodes,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final code in codes)
            if (client.codeIds.contains(code.id))
              Chip(label: Text(code.shortLabel(l10n))),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = [
      client.address,
      client.city,
      client.pinCode,
    ].whereType<String>().join(', ');

    final rows = <(String, String)>[
      if (client.email != null) (l10n.clientFormEmail, client.email!),
      if (address.isNotEmpty) (l10n.clientFormAddress, address),
      if (client.occupation != null)
        (l10n.clientFormOccupation, client.occupation!),
      if (client.annualIncomePaise != null)
        (l10n.clientFormIncome, formatRupees(client.annualIncomePaise!)),
      if (client.pan != null) (l10n.clientFormPan, maskPan(client.pan!)),
      if (client.aadhaar != null)
        (l10n.clientFormAadhaar, maskAadhaar(client.aadhaar!)),
    ];

    return _SectionCard(
      title: l10n.clientDetailsDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(label),
              subtitle: Text(value),
            ),
          Text(
            l10n.clientFormConsentRecorded(formatDate(client.consentAt)),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
