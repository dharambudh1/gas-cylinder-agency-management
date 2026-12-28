import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/di.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/storage/stock_calculator.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';
import '../transactions/transaction_form_screen.dart';

class DataEntryHomeScreen extends StatelessWidget {
  const DataEntryHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state;
    context.watch<AgencyCubit>();
    final data = context.read<AgencyCubit>().data;

    int totalFilled = 0;
    int totalEmpty = 0;
    for (final c in data.cylinderTypes) {
      final s = StockCalculator.summaryForType(data.movements, c.id);
      totalFilled += s.agencyFilled;
      totalEmpty += s.agencyEmpty;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Counter'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              getIt<AuthCubit>().logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Welcome, ${user?.displayName ?? 'Operator'}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              const DirectGiveTakeTabs(),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final data = context.read<AgencyCubit>().data;

    int filled = 0, empty = 0, withSuppliers = 0, withParties = 0;
    for (final c in data.cylinderTypes) {
      final s = StockCalculator.summaryForType(data.movements, c.id);
      filled += s.agencyFilled;
      empty += s.agencyEmpty;
      withSuppliers += s.withSuppliers;
      withParties += s.withParties;
    }
    final totalTracked = filled + empty + withSuppliers + withParties;

    final receivable = data.parties.fold<int>(
      0,
      (s, p) =>
          s +
          StockCalculator.partyReceivable(
            p.id,
            data.financialRecords,
            data.payments,
          ),
    );
    final payable = data.suppliers.fold<int>(
      0,
      (s, sup) =>
          s +
          StockCalculator.supplierPayable(
            sup.id,
            data.financialRecords,
            data.payments,
          ),
    );

    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1100 ? 4 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              getIt<AuthCubit>().logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            data.settings.agencyName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          // Direct Give / Take entry right on the Admin Dashboard
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const DirectGiveTakeTabs(),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: width >= 1100 ? 1.45 : 1.25,
            children: [
              AppKpiCard(
                title: 'Filled Stock',
                value: '$filled',
                subtitle: 'At agency',
                icon: Icons.propane_tank_rounded,
                color: AppColors.give,
                backgroundColor: AppColors.giveLight,
                onTap: () => context.go('/stock'),
              ),
              AppKpiCard(
                title: 'Empty Stock',
                value: '$empty',
                subtitle: 'At agency',
                icon: Icons.propane_tank_outlined,
                color: AppColors.emptyStock,
                backgroundColor: AppColors.emptyStockLight,
                onTap: () => context.go('/stock'),
              ),
              AppKpiCard(
                title: 'With Parties',
                value: '$withParties',
                subtitle: 'Return pending',
                icon: Icons.groups_rounded,
                color: AppColors.pending,
                backgroundColor: AppColors.pendingLight,
                onTap: () => context.go('/parties'),
              ),
              AppKpiCard(
                title: 'Total Tracked',
                value: '$totalTracked',
                subtitle: 'Physical cylinders',
                icon: Icons.inventory_2_rounded,
                color: AppColors.textPrimary,
                backgroundColor: AppColors.emptyStockLight,
                onTap: () => context.go('/stock'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
