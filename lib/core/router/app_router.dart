import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/clients/presentation/client_details_screen.dart';
import '../../features/clients/presentation/client_form_screen.dart';
import '../../features/clients/presentation/clients_screen.dart';
import '../../features/codes/presentation/code_form_screen.dart';
import '../../features/codes/presentation/codes_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/dues/dues_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/policies/policies_screen.dart';
import '../../features/policies/presentation/policy_details_screen.dart';
import '../../features/policies/presentation/policy_form_screen.dart';
import '../../features/shell/agent_shell.dart';

abstract final class AppRoutes {
  static const dashboard = '/';
  static const clients = '/clients';
  static const clientsAdd = '/clients/add';
  static String clientAddToFamily(String headId) =>
      '/clients/add?familyHead=$headId';
  static String clientDetails(String clientId) => '/clients/$clientId';
  static String clientEdit(String clientId) => '/clients/$clientId/edit';

  /// Pushed over any screen; pops with the new client's id.
  static const clientNewForResult = '/client/new';

  // Policy screens sit outside the tabs (pushed over them), so they open the
  // same way from a client's page and from the Policies tab.
  static String policyAdd(String clientId) => '/policy/add?client=$clientId';
  static String policyDetails(String policyId) => '/policy/$policyId';
  static String policyEdit(String policyId) => '/policy/$policyId/edit';
  static const policies = '/policies';
  static const dues = '/dues';
  static const more = '/more';
  static const codes = '/more/codes';
  static const codesAdd = '/more/codes/add';
  static String codeEdit(String codeId) => '/more/codes/$codeId';
}

// A provider (rather than a global) so the router can later react to login
// state and redirect signed-out users to the login screen.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      // Adds a client from inside another form and returns their id.
      GoRoute(
        path: AppRoutes.clientNewForResult,
        builder: (context, state) => const ClientFormScreen(returnNewId: true),
      ),
      // 'add' must come before ':policyId' so it isn't read as an id.
      GoRoute(
        path: '/policy/add',
        builder: (context, state) =>
            PolicyFormScreen(clientId: state.uri.queryParameters['client']),
      ),
      GoRoute(
        path: '/policy/:policyId',
        builder: (context, state) =>
            PolicyDetailsScreen(policyId: state.pathParameters['policyId']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) =>
                PolicyFormScreen(policyId: state.pathParameters['policyId']),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AgentShell(navigationShell: navigationShell),
        branches: [
          _branch(AppRoutes.dashboard, const DashboardScreen()),
          _branch(
            AppRoutes.clients,
            const ClientsScreen(),
            routes: [
              // 'add' must come before ':clientId' so it isn't read as an id.
              GoRoute(
                path: 'add',
                builder: (context, state) => ClientFormScreen(
                  familyHeadId: state.uri.queryParameters['familyHead'],
                ),
              ),
              GoRoute(
                path: ':clientId',
                builder: (context, state) => ClientDetailsScreen(
                  clientId: state.pathParameters['clientId']!,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => ClientFormScreen(
                      clientId: state.pathParameters['clientId'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          _branch(AppRoutes.policies, const PoliciesScreen()),
          _branch(AppRoutes.dues, const DuesScreen()),
          _branch(
            AppRoutes.more,
            const MoreScreen(),
            routes: [
              GoRoute(
                path: 'codes',
                builder: (context, state) => const CodesScreen(),
                routes: [
                  // 'add' must come before ':codeId' so it isn't read as an id.
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => const CodeFormScreen(),
                  ),
                  GoRoute(
                    path: ':codeId',
                    builder: (context, state) =>
                        CodeFormScreen(codeId: state.pathParameters['codeId']),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(
  String path,
  Widget screen, {
  List<RouteBase> routes = const [],
}) {
  return StatefulShellBranch(
    routes: [
      GoRoute(path: path, builder: (context, state) => screen, routes: routes),
    ],
  );
}
