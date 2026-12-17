import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../clients/data/clients_repository.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy_status.dart';
import '../reminders/reminder_sync.dart';
import 'quick_add.dart';

/// Tab index of More, where the + isn't shown.
const _moreTab = 4;

/// How long after the first Back on Home a second Back closes the app.
const _exitWindow = Duration(seconds: 2);

/// Bottom-navigation frame around the agent's main tabs. Each tab keeps its
/// own navigation history, so switching tabs doesn't lose your place. One
/// "+" in the same spot on every tab adds anything.
///
/// Back works like other Android apps: inside a tab it goes back a screen;
/// on another tab it goes to Home; on Home it asks for a second press
/// before closing, so the app is never left by accident.
class AgentShell extends ConsumerStatefulWidget {
  const AgentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AgentShell> createState() => _AgentShellState();
}

class _AgentShellState extends ConsumerState<AgentShell> {
  DateTime? _lastBack;

  void _onBack() {
    final shell = widget.navigationShell;
    if (shell.currentIndex != 0) {
      shell.goBranch(0);
      return;
    }
    final now = DateTime.now();
    final last = _lastBack;
    if (last != null && now.difference(last) < _exitWindow) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).backAgainToExit),
          duration: _exitWindow,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigationShell = widget.navigationShell;
    // Kept loaded so "Add policy" can list clients straight away.
    ref.watch(clientsProvider);
    // The Dues tab shows how many policies are in grace right now.
    final inGrace = duesIn(
      collectDues(
        ref.watch(policiesProvider).value ?? const [],
        todayInIndia(),
      ),
      DueBucket.inGrace,
    ).length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        // Keeps the morning reminders planned while the agent uses the app.
        body: ReminderSync(child: navigationShell),
        floatingActionButton: navigationShell.currentIndex == _moreTab
            ? null
            : FloatingActionButton(
                tooltip: l10n.quickAddTitle,
                onPressed: () => showQuickAdd(context, ref),
                child: const Icon(AppIcons.add),
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          // Tapping the tab you're already on jumps back to its first screen.
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.homeOutlined),
              selectedIcon: const Icon(AppIcons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.peopleOutline),
              selectedIcon: const Icon(AppIcons.people),
              label: l10n.navClients,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.descriptionOutlined),
              selectedIcon: const Icon(AppIcons.description),
              label: l10n.navPolicies,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: inGrace > 0,
                backgroundColor: AppColors.graceAmber,
                label: Text('$inGrace'),
                child: const Icon(AppIcons.eventOutlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: inGrace > 0,
                backgroundColor: AppColors.graceAmber,
                label: Text('$inGrace'),
                child: const Icon(AppIcons.event),
              ),
              label: l10n.navDues,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.moreHoriz),
              label: l10n.navMore,
            ),
          ],
        ),
      ),
    );
  }
}
