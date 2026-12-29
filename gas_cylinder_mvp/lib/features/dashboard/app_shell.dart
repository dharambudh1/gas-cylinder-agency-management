import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/di.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../shared/widgets/app_icon.dart';
import '../auth/auth_cubit.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.route, {this.adminOnly = false});

  final String label;
  final List<List<dynamic>> icon;
  final String route;
  final bool adminOnly;
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const List<_NavItem> _allItems = [
    _NavItem('Dashboard', AppIcons.dashboard, '/dashboard', adminOnly: true),
    _NavItem('Home', AppIcons.home, '/home'),
    _NavItem('Parties', AppIcons.parties, '/parties'),
    _NavItem('Stock', AppIcons.stock, '/stock'),
    _NavItem('Bills', AppIcons.bills, '/bills', adminOnly: true),
    _NavItem('Reports', AppIcons.reports, '/reports'),
    _NavItem('Settings', AppIcons.settings, '/settings', adminOnly: true),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state;
    final isAdmin = user?.role == UserRole.admin;
    final items = _allItems.where((i) {
      if (isAdmin && i.route == '/home') return false;
      if (!isAdmin && i.adminOnly) return false;
      return true;
    }).toList();

    final location = GoRouterState.of(context).matchedLocation;
    int selectedIndex = items.indexWhere((i) => location.startsWith(i.route));
    if (selectedIndex < 0) selectedIndex = 0;

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1024;
    final isTablet = width >= 600 && width < 1024;

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 232,
              color: Colors.white,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.propane_tank_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Gas Agency',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  isAdmin ? 'Admin' : 'Data Entry',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        children: [
                          for (int i = 0; i < items.length; i++)
                            ListTile(
                              selected: i == selectedIndex,
                              selectedTileColor: AppColors.primaryLight,
                              selectedColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              leading: AppIcon(items[i].icon),
                              title: Text(
                                items[i].label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              onTap: () => context.go(items[i].route),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const AppIcon(AppIcons.logout),
                      title: const Text('Logout'),
                      subtitle: Text(
                        user?.displayName ?? '',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        getIt<AuthCubit>().logout();
                        context.go('/login');
                      },
                    ),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => context.go(items[i].route),
              destinations: items
                  .take(7)
                  .map(
                    (i) => NavigationRailDestination(
                      icon: AppIcon(i.icon),
                      label: Text(i.label),
                    ),
                  )
                  .toList(),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IconButton(
                      tooltip: 'Logout',
                      onPressed: () {
                        getIt<AuthCubit>().logout();
                        context.go('/login');
                      },
                      icon: const AppIcon(AppIcons.logout),
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    // Mobile: up to 5 bottom nav destinations + drawer for extra Admin items
    final bottomItems = items.take(5).toList();
    int bottomIndex = bottomItems.indexWhere((i) => location.startsWith(i.route));
    if (bottomIndex < 0) bottomIndex = 0;

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.propane_tank_rounded,
                  color: AppColors.primary,
                ),
                title: const Text(
                  'Gas Agency MVP',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${user?.displayName ?? ''} • ${isAdmin ? 'Admin' : 'Data Entry'}',
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: items
                      .map(
                        (i) => ListTile(
                          leading: AppIcon(i.icon),
                          title: Text(i.label),
                          selected: location.startsWith(i.route),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.go(i.route);
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const AppIcon(AppIcons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.of(context).pop();
                  getIt<AuthCubit>().logout();
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomIndex,
        onDestinationSelected: (i) => context.go(bottomItems[i].route),
        destinations: bottomItems
            .map(
              (i) => NavigationDestination(
                icon: AppIcon(i.icon),
                label: i.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
