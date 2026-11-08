import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../policies/domain/policy_status.dart';

/// Each Dues section has its own colour, icon and title, used on the Dues
/// tab and the Home screen.
extension DueBucketStyle on DueBucket {
  Color get color => switch (this) {
    DueBucket.overdue => AppColors.warning,
    DueBucket.today => AppColors.motor,
    DueBucket.thisWeek => AppColors.info,
    DueBucket.thisMonth => AppColors.neutral,
    DueBucket.lapsed => AppColors.danger,
  };

  IconData get icon => switch (this) {
    DueBucket.overdue => Icons.hourglass_bottom,
    DueBucket.today => Icons.today,
    DueBucket.thisWeek => Icons.date_range,
    DueBucket.thisMonth => Icons.calendar_month_outlined,
    DueBucket.lapsed => Icons.error_outline,
  };

  String label(AppLocalizations l10n) => switch (this) {
    DueBucket.overdue => l10n.duesOverdue,
    DueBucket.today => l10n.duesToday,
    DueBucket.thisWeek => l10n.duesThisWeek,
    DueBucket.thisMonth => l10n.duesThisMonth,
    DueBucket.lapsed => l10n.duesLapsed,
  };
}
