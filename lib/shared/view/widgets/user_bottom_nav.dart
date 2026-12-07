import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UserBottomNav extends StatelessWidget {
  final Widget child;

  const UserBottomNav({super.key, required this.child});

  int _index(String location) {
    if (location.startsWith('/user/all-pgs')) return 1;
    if (location.startsWith('/user/favourites')) return 2;
    if (location.startsWith('/user/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _index(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) {
          const routes = [
            '/user/home',
            '/user/all-pgs',
            '/user/favourites',
            '/user/profile',
          ];
          context.go(routes[index]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.apartment), label: 'All PGs'),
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
