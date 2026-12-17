import 'package:flutter/material.dart';

import '../../core/config/app_info.dart';
import '../../l10n/app_localizations.dart';

/// The privacy policy in plain words. docs/privacy-policy.md holds the same
/// text for publishing on a web page (the Play Store needs a link); keep them
/// in step.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sections = [
      (l10n.privacyWhoTitle, l10n.privacyWho),
      (l10n.privacyWhatTitle, l10n.privacyWhat),
      (l10n.privacyPurposeTitle, l10n.privacyPurpose),
      (l10n.privacyWhereTitle, l10n.privacyWhere),
      (l10n.privacyAccessTitle, l10n.privacyAccess),
      (l10n.privacySharingTitle, l10n.privacySharing),
      (l10n.privacyScanTitle, l10n.privacyScan),
      (l10n.privacyCrashTitle, l10n.privacyCrash),
      (l10n.privacyRetentionTitle, l10n.privacyRetention),
      (l10n.privacySecurityTitle, l10n.privacySecurity),
      (l10n.privacyNeverTitle, l10n.privacyNever),
      (l10n.privacyConsentTitle, l10n.privacyConsent),
      (l10n.privacyChildrenTitle, l10n.privacyChildren),
      (l10n.privacyRightsTitle, l10n.privacyRights),
      (
        l10n.privacyGrievanceTitle,
        supportEmail.isEmpty
            ? l10n.privacyGrievanceNoEmail
            : l10n.privacyGrievance(supportEmail),
      ),
      (l10n.privacyChangesTitle, l10n.privacyChanges),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            l10n.privacyUpdated(privacyPolicyUpdated),
            style: theme.textTheme.bodySmall,
          ),
          for (final (title, body) in sections) ...[
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(body),
          ],
        ],
      ),
    );
  }
}
