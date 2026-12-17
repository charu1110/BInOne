import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../policies/domain/policy_status.dart';
import '../../core/theme/app_icons.dart';

/// Each list (in grace, due soon, lapsed, expired) has its own colour, icon,
/// title and one-line explanation, used on Home, the Dues tab and its page.
extension DueBucketStyle on DueBucket {
  Color get color => switch (this) {
    DueBucket.inGrace => AppColors.warning,
    DueBucket.dueSoon => AppColors.info,
    DueBucket.lapsed => AppColors.danger,
    DueBucket.expired => AppColors.otherType,
  };

  IconData get icon => switch (this) {
    DueBucket.inGrace => AppIcons.hourglassBottom,
    DueBucket.dueSoon => AppIcons.calendarMonthOutlined,
    DueBucket.lapsed => AppIcons.errorOutline,
    DueBucket.expired => AppIcons.eventBusyOutlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    DueBucket.inGrace => l10n.listInGrace,
    DueBucket.dueSoon => l10n.listDueSoon,
    DueBucket.lapsed => l10n.listLapsed,
    DueBucket.expired => l10n.listExpired,
  };

  String help(AppLocalizations l10n) => switch (this) {
    DueBucket.inGrace => l10n.listInGraceHelp,
    DueBucket.dueSoon => l10n.listDueSoonHelp,
    DueBucket.lapsed => l10n.listLapsedHelp,
    DueBucket.expired => l10n.listExpiredHelp,
  };

  String empty(AppLocalizations l10n) => switch (this) {
    DueBucket.inGrace => l10n.listInGraceEmpty,
    DueBucket.dueSoon => l10n.listDueSoonEmpty,
    DueBucket.lapsed => l10n.listLapsedEmpty,
    DueBucket.expired => l10n.listExpiredEmpty,
  };
}
