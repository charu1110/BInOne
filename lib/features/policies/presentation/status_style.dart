import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/claim.dart';
import '../domain/policy.dart';
import '../domain/policy_status.dart';
import '../domain/premium_payment.dart';
import 'policy_labels.dart';
import '../../../core/theme/app_icons.dart';

/// How each live status looks everywhere: same colour, icon and word.
extension LiveStatusStyle on LiveStatus {
  Color get color => switch (this) {
    LiveStatus.inForce => AppColors.success,
    LiveStatus.inGrace => AppColors.warning,
    LiveStatus.lapsed => AppColors.danger,
    LiveStatus.expired => AppColors.otherType,
    LiveStatus.matured => AppColors.info,
    LiveStatus.paidUp ||
    LiveStatus.surrendered ||
    LiveStatus.claimed => AppColors.neutral,
  };

  IconData get icon => switch (this) {
    LiveStatus.inForce => AppIcons.verifiedOutlined,
    LiveStatus.inGrace => AppIcons.hourglassBottom,
    LiveStatus.lapsed => AppIcons.errorOutline,
    LiveStatus.expired => AppIcons.eventBusyOutlined,
    LiveStatus.matured => AppIcons.celebrationOutlined,
    LiveStatus.paidUp => AppIcons.pauseCircleOutline,
    LiveStatus.surrendered => AppIcons.logout,
    LiveStatus.claimed => AppIcons.taskAlt,
  };

  String label(AppLocalizations l10n) => switch (this) {
    LiveStatus.inForce => l10n.statusInForce,
    LiveStatus.inGrace => l10n.statusInGrace,
    LiveStatus.lapsed => l10n.statusLapsed,
    LiveStatus.expired => l10n.statusExpired,
    LiveStatus.matured => l10n.statusMatured,
    LiveStatus.paidUp => PolicyStatus.paidUp.label(l10n),
    LiveStatus.surrendered => PolicyStatus.surrendered.label(l10n),
    LiveStatus.claimed => PolicyStatus.claimed.label(l10n),
  };
}

/// Each policy type has its own colour and icon.
extension PolicyTypeStyle on PolicyType {
  Color get color => switch (this) {
    PolicyType.life => AppColors.life,
    PolicyType.health => AppColors.health,
    PolicyType.motor => AppColors.motor,
    PolicyType.other => AppColors.otherType,
  };

  IconData get icon => switch (this) {
    PolicyType.life => AppIcons.favoriteOutline,
    PolicyType.health => AppIcons.localHospitalOutlined,
    PolicyType.motor => AppIcons.directionsCarOutlined,
    PolicyType.other => AppIcons.shieldOutlined,
  };
}

extension PaymentMethodLabel on PaymentMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentMethod.cash => l10n.methodCash,
    PaymentMethod.cheque => l10n.methodCheque,
    PaymentMethod.online => l10n.methodOnline,
    PaymentMethod.autoDebit => l10n.methodAutoDebit,
  };
}

/// Each claim status has its own word and colour.
extension ClaimStatusStyle on ClaimStatus {
  String label(AppLocalizations l10n) => switch (this) {
    ClaimStatus.filed => l10n.claimFiled,
    ClaimStatus.approved => l10n.claimApproved,
    ClaimStatus.settled => l10n.claimSettled,
    ClaimStatus.rejected => l10n.claimRejected,
  };

  Color get color => switch (this) {
    ClaimStatus.filed => AppColors.info,
    ClaimStatus.approved => AppColors.warning,
    ClaimStatus.settled => AppColors.success,
    ClaimStatus.rejected => AppColors.danger,
  };
}
