import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/home/ui/main_layout.dart';
import '../../features/transaction/ui/transaction_screen.dart';
import '../../features/item/ui/item_list_screen.dart';
import '../../features/history/ui/history_screen.dart';
import '../../features/akun/ui/akun_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/dashboard/ui/dashboard_screen.dart';
import '../../features/po_bill/ui/po_bills_screen.dart';
import '../../features/akun/ui/users_screen.dart';
import '../../features/akun/ui/health_screen.dart';
import '../../features/akun/ui/logs_screen.dart';
import '../../features/owner/ui/owner_hub_screen.dart';
import '../../features/attendance/ui/attendance_history_screen.dart';
import '../../features/cash_session/ui/cash_drawer_screen.dart';
import '../../features/inventory_logs/ui/audit_logs_screen.dart';
import '../../features/store/ui/stores_screen.dart';
import '../../features/auth/ui/register_screen.dart';
import '../../features/store/ui/subscription_screen.dart';

/// Routes accessible exclusively by the dev role.
/// Keep this list in sync with the ShellRoute children below.
const _kDevRoutes = [
  '/health',
  '/users',
  '/akun',
  '/logs',
  '/stores',
];

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AuthState>(ref.read(authProvider));

  ref.listen<AuthState>(authProvider, (_, next) {
    authNotifier.value = next;
  });

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = authNotifier.value;
      if (authState.isLoading) return null;

      final isLoggedIn = authState.token != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';

      if (isLoggedIn) {
        final isDev = authState.role == 'dev';
        final isOwner = authState.role == 'owner';
        if (isDev) {
          if (!_kDevRoutes.contains(state.matchedLocation)) {
            return '/akun';
          }
        } else {
          // Non-dev users shouldn't access developer-only routes
          if (state.matchedLocation == '/health') {
            return '/';
          }
          if (state.matchedLocation == '/logs' && !isOwner) {
            return '/';
          }
          if (state.matchedLocation == '/users' && !isOwner) {
            return '/';
          }
          if (state.matchedLocation == '/stores' && !isOwner) {
            return '/';
          }
          // Non-owners shouldn't access owner hub
          if (state.matchedLocation == '/owner' && !isOwner) {
            return '/';
          }
          if (isAuthRoute) {
            return isOwner ? '/owner' : '/';
          }
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/owner',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const OwnerHubScreen(),
            ),
          ),
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const TransactionScreen(),
            ),
          ),
          GoRoute(
            path: '/po-bills',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const POBillsScreen(),
            ),
          ),
          GoRoute(
            path: '/items',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ItemListScreen(),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const HistoryScreen(),
            ),
          ),
          GoRoute(
            path: '/akun',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const AkunScreen()),
          ),
          GoRoute(
            path: '/users',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const UsersScreen(),
            ),
          ),
          GoRoute(
            path: '/health',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const HealthScreen(),
            ),
          ),
          GoRoute(
            path: '/logs',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const LogsScreen()),
          ),
          GoRoute(
            path: '/attendance-history',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AttendanceHistoryScreen(),
            ),
          ),
          GoRoute(
            path: '/cash-drawer',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const CashDrawerScreen(),
            ),
          ),
          GoRoute(
            path: '/audit-logs',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AuditLogsScreen(),
            ),
          ),
          GoRoute(
            path: '/store-info',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const StoresScreen(),
            ),
          ),
          GoRoute(
            path: '/stores',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const StoresScreen(),
            ),
          ),
          GoRoute(
            path: '/subscription',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const SubscriptionScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
