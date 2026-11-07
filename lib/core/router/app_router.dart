import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/clients/clients_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/dues/dues_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/policies/policies_screen.dart';
import '../../features/shell/agent_shell.dart';

abstract final class AppRoutes {
  static const dashboard = '/';
  static const clients = '/clients';
  static const policies = '/policies';
  static const dues = '/dues';
  static const more = '/more';
}

// A provider (rather than a global) so the router can later react to login
// state and redirect signed-out users to the login screen.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AgentShell(navigationShell: navigationShell),
        branches: [
          _branch(AppRoutes.dashboard, const DashboardScreen()),
          _branch(AppRoutes.clients, const ClientsScreen()),
          _branch(AppRoutes.policies, const PoliciesScreen()),
          _branch(AppRoutes.dues, const DuesScreen()),
          _branch(AppRoutes.more, const MoreScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
