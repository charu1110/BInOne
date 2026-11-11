import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../backup/data_section.dart';
import '../demo/demo_data_section.dart';
import 'account_section.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l10n.moreMyCodes),
              subtitle: Text(l10n.moreMyCodesSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.codes),
            ),
          ),
          const DataSection(),
          const AccountSection(),
          // Only in builds installed from the laptop, never in the app
          // agents download.
          if (kDebugMode) const DemoDataSection(),
        ],
      ),
    );
  }
}
