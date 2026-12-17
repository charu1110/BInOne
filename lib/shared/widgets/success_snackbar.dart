import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';

/// A green "✓ done" message at the bottom of the screen after a save, so
/// the agent sees their work landed.
///
/// Takes the messenger rather than a context because the form that saved
/// usually closes straight away.
void showSuccess(ScaffoldMessengerState messenger, String message) {
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: AppColors.success,
      content: Row(
        children: [
          const Icon(AppIcons.checkCircle, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}
