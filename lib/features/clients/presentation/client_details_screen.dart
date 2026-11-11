import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/client_classes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/contact_links.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../../followups/follow_ups_card.dart';
import '../../policies/presentation/client_policies_card.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_rules.dart';
import 'client_labels.dart';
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
              // The agent's briefing comes first, so it's read before a call.
              if (client.remarks != null) ...[
                _RemarksCard(remarks: client.remarks!),
                const SizedBox(height: 12),
              ],
              _Header(client: client),
              const SizedBox(height: 12),
              ClientPoliciesCard(clientId: clientId),
              FamilySection(client: client, all: all),
              ..._detailSections(context, client),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Text(
                  l10n.clientFormConsentRecorded(formatDate(client.consentAt)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Name, avatar, class and age at a glance, with big Call and WhatsApp
/// buttons.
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
    final clientClass = clientClassById(client.clientClass);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                NameAvatar(name: client.name, radius: 30),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatMobile(client.mobile),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        [
                          ?client.gender?.label(l10n),
                          l10n.clientDetailsAge(
                            age,
                            formatDate(client.dateOfBirth),
                          ),
                        ].join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (clientClass != null) ...[
                        const SizedBox(height: 6),
                        ToneBadge(
                          label: l10n.clientClassLabel(clientClass.name),
                          color: clientClass.color,
                          icon: Icons.star,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.info,
                    ),
                    onPressed: () => _open(context, callUri(client.mobile)),
                    icon: const Icon(Icons.call),
                    label: Text(l10n.clientDetailsCall),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.whatsapp,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _open(context, whatsAppUri(client.mobile)),
                    icon: const Icon(Icons.chat),
                    label: Text(l10n.clientDetailsWhatsApp),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // "Call me next week" — so the agent doesn't have to remember.
            Consumer(
              builder: (context, ref, _) => OutlinedButton.icon(
                onPressed: () => editFollowUp(context, ref, client: client),
                icon: const Icon(Icons.phone_callback_outlined),
                label: Text(l10n.followUpAddForClient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The optional details, grouped into coloured cards. Groups with nothing
/// filled in are left out.
List<Widget> _detailSections(BuildContext context, Client client) {
  final l10n = AppLocalizations.of(context);
  final address = [
    client.address,
    client.city,
    client.pinCode,
  ].whereType<String>().join(', ');

  final groups = [
    (
      l10n.clientDetailsRelatives,
      Icons.diversity_3_outlined,
      AppColors.family,
      [
        if (client.fatherName != null)
          (l10n.clientFormFatherName, client.fatherName!),
        if (client.motherName != null)
          (l10n.clientFormMotherName, client.motherName!),
        if (client.spouseName != null)
          (l10n.clientFormSpouseName, client.spouseName!),
      ],
    ),
    (
      l10n.clientDetailsContact,
      Icons.home_outlined,
      AppColors.info,
      [
        if (client.email != null) (l10n.clientFormEmail, client.email!),
        if (address.isNotEmpty) (l10n.clientFormAddress, address),
      ],
    ),
    (
      l10n.clientDetailsWork,
      Icons.work_outline,
      AppColors.money,
      [
        if (client.occupation != null)
          (l10n.clientFormOccupation, client.occupation!),
        if (client.annualIncomePaise != null)
          (l10n.clientFormIncome, formatRupees(client.annualIncomePaise!)),
      ],
    ),
    (
      l10n.clientDetailsIds,
      Icons.badge_outlined,
      AppColors.neutral,
      [
        if (client.pan != null) (l10n.clientFormPan, maskPan(client.pan!)),
        if (client.aadhaar != null)
          (l10n.clientFormAadhaar, maskAadhaar(client.aadhaar!)),
      ],
    ),
  ];

  return [
    for (final (title, icon, color, rows) in groups)
      if (rows.isNotEmpty)
        SectionCard(
          title: title,
          icon: icon,
          color: color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (label, value) in rows) _InfoRow(label, value),
            ],
          ),
        ),
  ];
}

/// A small grey label over its value.
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The agent's private briefing, highlighted at the top of the page.
class _RemarksCard extends StatelessWidget {
  const _RemarksCard({required this.remarks});

  final String remarks;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, AppColors.gold);
    return Card(
      margin: EdgeInsets.zero,
      color: tone.container,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.sticky_note_2, color: tone.color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                remarks,
                style: TextStyle(
                  color: tone.onContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
