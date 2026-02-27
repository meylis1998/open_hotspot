import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static const _destinations = [
    NavigationRailDestination(
      icon: Icon(Icons.wifi),
      selectedIcon: Icon(Icons.wifi),
      label: Text('Hotspot'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.devices),
      selectedIcon: Icon(Icons.devices),
      label: Text('Clients'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.bar_chart),
      selectedIcon: Icon(Icons.bar_chart),
      label: Text('Bandwidth'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.settings),
      selectedIcon: Icon(Icons.settings),
      label: Text('Settings'),
    ),
  ];

  static const _paths = ['/hotspot', '/clients', '/bandwidth', '/settings'];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _paths.indexWhere((p) => location.startsWith(p));
    return index >= 0 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _selectedIndex(context);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              context.go(_paths[index]);
            },
            labelType: NavigationRailLabelType.all,
            destinations: _destinations,
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
