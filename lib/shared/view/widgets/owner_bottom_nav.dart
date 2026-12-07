import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OwnerBottomNav extends StatelessWidget {
  final Widget child;

  const OwnerBottomNav({super.key, required this.child});

  int _index(String location) {
    if (location.startsWith('/owner/favourites')) return 1;
    if (location.startsWith('/owner/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index(location),
        onDestinationSelected: (index) {
          const routes = ['/owner/home', '/owner/favourites', '/owner/profile'];
          context.go(routes[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            label: 'Favourites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
