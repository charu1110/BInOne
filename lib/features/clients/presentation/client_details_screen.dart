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
import '../../../shared/widgets/blue_header.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../followups/follow_ups_card.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy_rules.dart';
import '../../policies/presentation/client_policies_card.dart';
import '../../policies/presentation/payouts_card.dart';
import '../../reports/agent_profile.dart';
import '../../reports/client_report_action.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_rules.dart';
import '../domain/family_rules.dart';
import 'client_labels.dart';
import 'family_section.dart';
import '../../../core/theme/app_icons.dart';

class ClientDetailsScreen extends ConsumerWidget {
  const ClientDetailsScreen({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider);
    // Kept loaded for the PDF report button.
    ref
      ..watch(policiesProvider)
      ..watch(profileProvider);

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
            // Square bottom: the blue panel below continues it.
            shape: const RoundedRectangleBorder(),
            title: Text(client.name),
            actions: [
              // This client's (or family's) policies as a PDF to share.
              IconButton(
                tooltip: l10n.reportsClientPdf,
                icon: const Icon(AppIcons.pictureAsPdfOutlined),
                onPressed: () =>
                    shareClientReport(context, ref, client: client, all: all),
              ),
              IconButton(
                tooltip: l10n.clientDetailsEdit,
                icon: const Icon(AppIcons.editOutlined),
                onPressed: () => context.push(AppRoutes.clientEdit(clientId)),
              ),
            ],
          ),
          body: _ClientBody(client: client, all: all),
        );
      },
    );
  }
}

enum _ClientTab { policies, family, details }

/// Briefing and header on top, then one part of the client at a time.
class _ClientBody extends StatefulWidget {
  const _ClientBody({required this.client, required this.all});

  final Client client;
  final List<Client> all;

  @override
  State<_ClientBody> createState() => _ClientBodyState();
}

class _ClientBodyState extends State<_ClientBody> {
  _ClientTab _tab = _ClientTab.policies;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final client = widget.client;

    return ListView(
      // Room so the + button never covers the last button.
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        BlueHeader(
          children: [
            ..._headerLines(context, client),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                HeaderButton(
                  icon: AppIcons.call,
                  label: l10n.clientDetailsCall,
                  onPressed: () => _open(context, callUri(client.mobile)),
                ),
                HeaderButton(
                  icon: AppIcons.chat,
                  label: l10n.clientDetailsWhatsApp,
                  onPressed: () => _open(context, whatsAppUri(client.mobile)),
                ),
                Consumer(
                  builder: (context, ref, _) => HeaderButton(
                    icon: AppIcons.documentScannerOutlined,
                    label: l10n.clientScan,
                    onPressed: () => _scanForClient(context, ref, client),
                  ),
                ),
                // "Call me next week" — so the agent doesn't have to remember.
                Consumer(
                  builder: (context, ref, _) => HeaderButton(
                    icon: AppIcons.phoneCallbackOutlined,
                    label: l10n.followUpShort,
                    onPressed: () => editFollowUp(context, ref, client: client),
                  ),
                ),
              ],
            ),
            HeaderTabs<_ClientTab>(
              tabs: {
                _ClientTab.policies: l10n.clientPoliciesTitle,
                _ClientTab.family: l10n.familyTitle,
                _ClientTab.details: l10n.tabDetails,
              },
              selected: _tab,
              onSelected: (tab) => setState(() => _tab = tab),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // The agent's briefing comes first, so it's read before a call.
        if (client.remarks != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _RemarksCard(remarks: client.remarks!),
          ),
        ...[
          for (final part in switch (_tab) {
            _ClientTab.policies => [
              // Money coming back first: what clients ask about most.
              PayoutsCard(
                clientIds: {client.id!},
                title: l10n.payoutsClientTitle,
              ),
              ClientPoliciesCard(clientId: client.id!),
            ],
            _ClientTab.family => [
              if (familyOf(client, widget.all) case final family?)
                PayoutsCard(
                  clientIds: {for (final c in family.everyone) c.id!},
                  title: l10n.payoutsFamilyTitle,
                ),
              FamilySection(client: client, all: widget.all),
            ],
            _ClientTab.details => [
              ..._detailSections(context, client),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Text(
                  l10n.clientFormConsentRecorded(formatDate(client.consentAt)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          })
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: part,
            ),
        ],
      ],
    );
  }

  /// A new policy from a document, or new details for one of theirs.
  Future<void> _scanForClient(
    BuildContext context,
    WidgetRef ref,
    Client client,
  ) async {
    final l10n = AppLocalizations.of(context);
    final policies = policiesOfClient(
      ref.read(policiesProvider).value ?? const [],
      client.id!,
    );
    final choice = await showModalBottomSheet<String>(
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
                leading: const Icon(AppIcons.noteAddOutlined),
                title: Text(l10n.clientScanNew),
                subtitle: Text(l10n.clientScanNewHelp),
                onTap: () => Navigator.pop(context, ''),
              ),
              if (policies.isNotEmpty) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Text(
                    l10n.clientScanUpdate,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                for (final policy in policies)
                  ListTile(
                    leading: const Icon(AppIcons.update),
                    title: Text(
                      l10n.policyTileTitle(
                        policy.insurerName,
                        policy.policyNumber,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, policy.id),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    await context.push(
      choice.isEmpty
          ? AppRoutes.scanForClient(client.id!)
          : AppRoutes.policyScan(choice),
    );
  }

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
}

/// Who they are at a glance, on the blue panel: phone, birthday, wedding
/// anniversary, address and class.
List<Widget> _headerLines(BuildContext context, Client client) {
  final l10n = AppLocalizations.of(context);
  final today = todayInIndia();
  final age = ageOn(client.dateOfBirth, today);
  final clientClass = clientClassById(client.clientClass);
  final address = [
    client.address,
    client.city,
    client.pinCode,
  ].whereType<String>().join(', ');
  final married = client.weddingAnniversary;
  return [
    BlueHeaderLine(
      icon: AppIcons.phoneOutlined,
      text: [
        formatMobile(client.mobile),
        if (clientClass != null) l10n.clientClassLabel(clientClass.name),
      ].join(' · '),
    ),
    BlueHeaderLine(
      icon: AppIcons.cakeOutlined,
      text: [
        ?client.gender?.label(l10n),
        l10n.clientDetailsAge(age, formatDate(client.dateOfBirth)),
      ].join(' · '),
    ),
    if (married != null)
      BlueHeaderLine(
        icon: AppIcons.favoriteOutline,
        text: l10n.clientDetailsMarried(
          formatDate(married),
          ageOn(married, today),
        ),
      ),
    if (address.isNotEmpty)
      BlueHeaderLine(icon: AppIcons.homeOutlined, text: address),
  ];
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
      AppIcons.diversity3Outlined,
      AppColors.family,
      [
        if (client.fatherName != null)
          (l10n.clientFormFatherName, client.fatherName!),
        if (client.motherName != null)
          (l10n.clientFormMotherName, client.motherName!),
        if (client.spouseName != null)
          (l10n.clientFormSpouseName, client.spouseName!),
        if (client.weddingAnniversary != null)
          (l10n.weddingAnniversary, formatDate(client.weddingAnniversary!)),
      ],
    ),
    (
      l10n.clientDetailsContact,
      AppIcons.homeOutlined,
      AppColors.info,
      [
        if (client.email != null) (l10n.clientFormEmail, client.email!),
        if (address.isNotEmpty) (l10n.clientFormAddress, address),
      ],
    ),
    (
      l10n.clientDetailsWork,
      AppIcons.workOutline,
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
      AppIcons.badgeOutlined,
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
            Icon(AppIcons.stickyNote2, color: tone.color),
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
