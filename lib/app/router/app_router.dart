import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/adaptive_navigation.dart';
import '../../features/customers/presentation/screens/customers_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/history/presentation/screens/session_detail_screen.dart';
import '../../features/reports/presentation/screens/receipt_preview_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/rice_types/presentation/screens/rice_types_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/weighing/presentation/screens/weighing_screen.dart';
import '../../features/weighing/presentation/screens/fast_weighing_keypad_screen.dart';
import '../../features/weighing/presentation/screens/weighing_table_screen.dart';
import '../../features/backup/presentation/screens/backup_restore_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter? globalRouterInstance;

void navigateToAppRoute(String route) {
  try {
    if (globalRouterInstance != null) {
      if (route == '/weighing' || route == '/history' || route == '/') {
        globalRouterInstance!.go(route);
      } else {
        globalRouterInstance!.push(route);
      }
    } else if (rootNavigatorKey.currentContext != null) {
      final context = rootNavigatorKey.currentContext!;
      if (route == '/weighing' || route == '/history' || route == '/') {
        context.go(route);
      } else {
        context.push(route);
      }
    }
  } catch (e) {
    debugPrint('navigateToAppRoute error: $e');
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Stateful shell route for bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptiveNavigationScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Dashboard (ទំព័រដើម)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),

          // Branch 1: Weighing (កត់ត្រា)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/weighing',
                builder: (context, state) => const FastWeighingKeypadScreen(),
              ),
            ],
          ),

          // Branch 2: History (ប្រវត្តិ)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),

          // Branch 3: Settings (ការកំណត់)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Standalone Fullscreen Routes
      GoRoute(
        path: '/reports',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/manual-weighing',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final sessionId = extra?['sessionId'] as int?;
          return WeighingScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/customers',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CustomersScreen(),
      ),
      GoRoute(
        path: '/rice-types',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RiceTypesScreen(),
      ),
      GoRoute(
        path: '/fast-weighing',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const FastWeighingKeypadScreen(),
      ),
      GoRoute(
        path: '/weighing-table',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const WeighingTableScreen(),
      ),
      GoRoute(
        path: '/backup',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BackupRestoreScreen(),
      ),
      GoRoute(
        path: '/receipt/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ReceiptPreviewScreen(sessionId: id);
        },
      ),
      GoRoute(
        path: '/session-detail/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return SessionDetailScreen(sessionId: id);
        },
      ),
    ],
  );
  globalRouterInstance = router;
  return router;
});
