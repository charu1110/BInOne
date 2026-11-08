import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/agency_code.dart';

extension CodeTypeLabel on CodeType {
  String label(AppLocalizations l10n) => switch (this) {
    CodeType.agent => l10n.codeTypeAgent,
    CodeType.partner => l10n.codeTypePartner,
    CodeType.posp => l10n.codeTypePosp,
    CodeType.other => l10n.codeTypeOther,
  };
}

/// Each kind of code has its own colour and icon.
extension CodeTypeStyle on CodeType {
  Color get color => switch (this) {
    CodeType.agent => AppColors.info,
    CodeType.partner => AppColors.family,
    CodeType.posp => AppColors.money,
    CodeType.other => AppColors.neutral,
  };

  IconData get icon => switch (this) {
    CodeType.agent => Icons.badge,
    CodeType.partner => Icons.handshake,
    CodeType.posp => Icons.storefront,
    CodeType.other => Icons.label,
  };
}

extension AgencyCodeLabels on AgencyCode {
  String title(AppLocalizations l10n) =>
      l10n.codeTitle(type.label(l10n), codeNumber);

  /// "LIC · 0123456X", plus the family member's name for their codes.
  String shortLabel(AppLocalizations l10n) {
    final label = l10n.codeShortLabel(insurerName, codeNumber);
    return holder == CodeHolder.family && holderName != null
        ? l10n.codeHolderFamilyLabel(label, holderName!)
        : label;
  }

  String holderLabel(AppLocalizations l10n) {
    if (holder == CodeHolder.self) return l10n.codeHolderSelf;
    final name = holderName ?? l10n.codeHolderFamily;
    return holderRelation == null
        ? name
        : l10n.codeHolderFamilyLabel(name, holderRelation!);
  }
}
