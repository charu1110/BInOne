import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';
import '../codes/data/codes_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasNoCodes = ref.watch(codesProvider).value?.isEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: hasNoCodes
          ? EmptyState(
              icon: Icons.badge_outlined,
              title: l10n.dashboardFirstCodeTitle,
              message: l10n.dashboardFirstCodeMessage,
              actionLabel: l10n.dashboardFirstCodeAction,
              onAction: () => context.go(AppRoutes.codesAdd),
            )
          : EmptyState(
              icon: Icons.space_dashboard_outlined,
              title: l10n.dashboardEmptyTitle,
              message: l10n.dashboardEmptyMessage,
            ),
    );
  }
}
