import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/blue_header.dart';
import '../../shared/widgets/name_avatar.dart';
import '../../shared/widgets/settings_group.dart';
import '../access/access_repository.dart';
import '../backup/data_section.dart';
import '../demo/demo_data_section.dart';
import '../reports/agent_profile.dart';
import 'account_section.dart';
import 'privacy_section.dart';
import '../../core/theme/app_icons.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = ref.watch(accessProvider).value?.isAdmin ?? false;

    final session = ref.watch(sessionProvider).value;
    final profileName = ref.watch(profileProvider).value?.name;
    final contact =
        session?.email ??
        (session?.phoneNumber == null
            ? null
            : formatMobile(session!.phoneNumber!));
    final name = profileName ?? contact ?? l10n.appTitle;

    return Scaffold(
      appBar: AppBar(
        // Square bottom: the blue profile strip continues it.
        shape: const RoundedRectangleBorder(),
        title: Text(l10n.navMore),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          BlueHeader(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(
                      initialsOf(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (contact != null && contact != name)
                          Text(
                            contact,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final part in [
            const AccountSection(),
            SettingsGroup(
              title: l10n.moreBusiness,
              children: [
                ListTile(
                  leading: const Icon(AppIcons.badgeOutlined),
                  title: Text(l10n.moreMyCodes),
                  subtitle: Text(l10n.moreMyCodesSubtitle),
                  trailing: const Icon(AppIcons.chevronRight),
                  onTap: () => context.go(AppRoutes.codes),
                ),
                // Only the owner (admins) approves who may use BInOne.
                if (isAdmin)
                  ListTile(
                    leading: const Icon(AppIcons.howToRegOutlined),
                    title: Text(l10n.approveTitle),
                    subtitle: Text(l10n.approveMoreSubtitle),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push(AppRoutes.approveAgents),
                  ),
                ListTile(
                  leading: const Icon(AppIcons.pictureAsPdfOutlined),
                  title: Text(l10n.reportsTitle),
                  subtitle: Text(l10n.reportsMoreSubtitle),
                  trailing: const Icon(AppIcons.chevronRight),
                  onTap: () => context.push(AppRoutes.reports),
                ),
              ],
            ),
            const DataSection(),
            const PrivacySection(),
            // Only in builds installed from the laptop, never in the app
            // agents download.
            if (kDebugMode) const DemoDataSection(),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: part,
            ),
        ],
      ),
    );
  }
}
