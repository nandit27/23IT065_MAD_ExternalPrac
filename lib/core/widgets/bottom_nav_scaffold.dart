import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class BottomNavScaffold extends StatelessWidget {
  final Widget child;

  const BottomNavScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    int getCurrentIndex() {
      if (location.startsWith('/booking')) return 0;
      if (location.startsWith('/queue')) return 1;
      if (location.startsWith('/appointments')) return 2;
      if (location.startsWith('/search')) return 3;
      return 0;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: NavigationBar(
              height: 64,
              elevation: 0,
              backgroundColor: Colors.transparent,
              indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              selectedIndex: getCurrentIndex(),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              onDestinationSelected: (index) {
                switch (index) {
                  case 0: context.go('/booking'); break;
                  case 1: context.go('/queue'); break;
                  case 2: context.go('/appointments'); break;
                  case 3: context.go('/search'); break;
                }
              },
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.add_box_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                  selectedIcon: Icon(Icons.add_box_rounded, color: Theme.of(context).colorScheme.primary),
                  label: 'Book',
                ),
                NavigationDestination(
                  icon: Icon(Icons.layers_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                  selectedIcon: Icon(Icons.layers_rounded, color: Theme.of(context).colorScheme.primary),
                  label: 'Queue',
                ),
                NavigationDestination(
                  icon: Icon(Icons.event_note_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                  selectedIcon: Icon(Icons.event_note_rounded, color: Theme.of(context).colorScheme.primary),
                  label: 'Bookings',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                  selectedIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
                  label: 'Search',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
