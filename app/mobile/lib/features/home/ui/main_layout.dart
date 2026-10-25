import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';

class MainLayout extends ConsumerWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final role = authState.role;
    final isOwner = role == 'owner';
    final location = GoRouterState.of(context).matchedLocation;

    // When owner is on the ERP Hub screen, render full-screen without bottom navigation
    if (isOwner && location == '/owner') {
      return Scaffold(body: child);
    }

    final List<NavigationDestination> destinations = [];
    final List<String> paths = [];

    if (isOwner) {
      // Owner persona sub-screen navigation with quick return to ERP Hub
      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view_rounded),
          label: 'ERP Hub',
        ),
      );
      paths.add('/owner');

      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.analytics_outlined),
          selectedIcon: Icon(Icons.analytics),
          label: 'Dashboard',
        ),
      );
      paths.add('/dashboard');

      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          selectedIcon: Icon(Icons.shopping_cart),
          label: 'Transaction',
        ),
      );
      paths.add('/');

      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Items',
        ),
      );
      paths.add('/items');

      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Account',
        ),
      );
      paths.add('/akun');
    } else if (role == 'dev') {
      // Dev persona — single console tab keeps nav bar present and functional
      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.terminal_outlined),
          selectedIcon: Icon(Icons.terminal),
          label: 'Dev Console',
        ),
      );
      paths.add('/akun');
    } else {
      // Cashier and Admin personas
      final showItemTab = role == 'admin' || role == 'cashier';
      final showHistoryTab = role == 'admin' || role == 'cashier';
      final showTransaksiTab = role == 'admin' || role == 'cashier';

      if (showTransaksiTab) {
        destinations.add(
          const NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Transaction',
          ),
        );
        paths.add('/');
      }

      if (showItemTab) {
        destinations.add(
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Items',
          ),
        );
        paths.add('/items');
      }

      if (showHistoryTab) {
        destinations.add(
          const NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        );
        paths.add('/history');
      }

      // Always show Akun tab
      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Account',
        ),
      );
      paths.add('/akun');
    }

    // Calculate current index based on route
    int currentIndex = paths.indexOf(location);
    if (currentIndex == -1) currentIndex = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: destinations.length > 1
          ? NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) {
                if (index >= 0 && index < paths.length) {
                  context.go(paths[index]);
                }
              },
              destinations: destinations,
            )
          : null,
    );
  }
}
