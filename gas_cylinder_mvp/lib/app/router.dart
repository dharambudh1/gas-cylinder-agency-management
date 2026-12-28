import 'package:go_router/go_router.dart';
import '../core/models/models.dart';
import '../features/auth/auth_cubit.dart';
import '../features/auth/login_screen.dart';
import '../features/bills/bills_screen.dart';
import '../features/cylinder_types/cylinder_types_screen.dart';
import '../features/dashboard/app_shell.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/parties/parties_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/stock/stock_screen.dart';
import '../features/transactions/transaction_form_screen.dart';
import '../features/transactions/transactions_screen.dart';
import 'di.dart';

const _adminRoutes = {
  '/dashboard',
  '/bills',
  '/cylinder-types',
  '/settings',
};

GoRouter createRouter() {
  final auth = getIt<AuthCubit>();

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final user = auth.state;
      final loc = state.matchedLocation;

      if (user == null) {
        return loc == '/login' ? null : '/login';
      }
      if (loc == '/login') {
        return user.role == UserRole.admin ? '/dashboard' : '/home';
      }
      if (user.role != UserRole.admin &&
          _adminRoutes.any((r) => loc.startsWith(r))) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (_, __, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, __) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/home',
            builder: (_, __) => const DataEntryHomeScreen(),
          ),
          GoRoute(
            path: '/parties',
            builder: (_, __) => const PartiesScreen(),
          ),
          GoRoute(
            path: '/stock',
            builder: (_, __) => const StockScreen(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (_, __) => const TransactionsScreen(),
          ),
          GoRoute(
            path: '/transactions/give',
            builder: (_, state) => TransactionFormScreen(
              mode: TxnFormMode.give,
              initialPartyId: state.uri.queryParameters['partyId'],
            ),
          ),
          GoRoute(
            path: '/transactions/take',
            builder: (_, state) => TransactionFormScreen(
              mode: TxnFormMode.take,
              initialPartyId: state.uri.queryParameters['partyId'],
            ),
          ),
          GoRoute(
            path: '/transactions/:id',
            builder: (_, state) => TransactionDetailScreen(
              transactionId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/bills',
            builder: (_, __) => const BillsScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (_, __) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/cylinder-types',
            builder: (_, __) => const CylinderTypesScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
}
