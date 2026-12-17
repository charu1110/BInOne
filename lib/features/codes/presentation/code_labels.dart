import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/agency_code.dart';
import '../../../core/theme/app_icons.dart';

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
    CodeType.agent => AppIcons.badge,
    CodeType.partner => AppIcons.handshake,
    CodeType.posp => AppIcons.storefront,
    CodeType.other => AppIcons.label,
  };
}

extension AgencyCodeLabels on AgencyCode {
  String title(AppLocalizations l10n) =>
      l10n.codeTitle(type.label(l10n), codeNumber);

  /// Who the code is known by: its short name, else whose it is ("Me",
  /// or the family member's name).
  String whose(AppLocalizations l10n) =>
      shortName ??
      (holder == CodeHolder.family && holderName != null
          ? holderName!
          : l10n.codeHolderSelf);

  /// "Me · LIC · 0123456X" — whose first, so codes are recognised by name.
  String shortLabel(AppLocalizations l10n) =>
      l10n.codeLabelWithWhose(whose(l10n), insurerName, codeNumber);

  /// "LIC · Agent code · 0123456X", under [whose] in pickers.
  String details(AppLocalizations l10n) =>
      l10n.codeDetails(insurerName, type.label(l10n), codeNumber);

  String holderLabel(AppLocalizations l10n) {
    if (holder == CodeHolder.self) return l10n.codeHolderSelf;
    final name = holderName ?? l10n.codeHolderFamily;
    return holderRelation == null
        ? name
        : l10n.codeHolderFamilyLabel(name, holderRelation!);
  }
}
