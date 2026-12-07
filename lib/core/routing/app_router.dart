import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/view/pages/forgot_password_page.dart';
import '../../features/auth/view/pages/login_page.dart';
import '../../features/auth/view/pages/register_page.dart';
import '../../features/auth/view/pages/splash_page.dart';
import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/auth/viewmodel/auth_state.dart';
import '../../features/notifications/view/pages/notifications_page.dart';
import '../../features/owner/view/pages/add_pg_page.dart';
import '../../features/owner/view/pages/edit_pg_page.dart';
import '../../features/owner/view/pages/owner_dashboard_page.dart';
import '../../features/owner/view/pages/owner_favourites_page.dart';
import '../../features/owner/view/pages/owner_profile_page.dart';
import '../../features/user/view/pages/all_pgs_page.dart';
import '../../features/user/view/pages/compare_page.dart';
import '../../features/user/view/pages/favourites_page.dart';
import '../../features/user/view/pages/pg_details_page.dart';
import '../../features/user/view/pages/user_home_page.dart';
import '../../features/user/view/pages/user_profile_page.dart';
import '../../shared/model/pg_model.dart';
import '../../shared/view/widgets/owner_bottom_nav.dart';
import '../../shared/view/widgets/user_bottom_nav.dart';
import '../constants/app_constants.dart';

class AppRouter {
  AppRouter._();

  static String homeForRole(String role) {
    return role == AppConstants.roleOwner ? '/owner/home' : '/user/home';
  }

  static String? redirectFor(AuthState auth, String location) {
    final isAuthPage =
        location == '/login' ||
        location == '/register' ||
        location == '/forgot-password';

    if (auth is AuthInitial || auth is AuthLoading) {
      if (location == '/splash' || isAuthPage) {
        return null;
      }
      return '/splash';
    }

    if (location == '/splash') {
      if (auth is Authenticated) {
        return homeForRole(auth.role);
      }
      return '/login';
    }

    if (auth is! Authenticated && !isAuthPage) {
      return '/login';
    }

    if (auth is Authenticated) {
      final home = homeForRole(auth.role);
      if (isAuthPage || location == '/') {
        return home;
      }
      if (auth.role == AppConstants.roleUser && location.startsWith('/owner')) {
        return '/user/home';
      }
      if (auth.role == AppConstants.roleOwner && location.startsWith('/user')) {
        return '/owner/home';
      }
    }

    return null;
  }

  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) =>
          redirectFor(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/', redirect: (_, _) => '/splash'),
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
        GoRoute(
          path: '/forgot-password',
          builder: (_, _) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (_, _) => const NotificationsPage(),
        ),
        ShellRoute(
          builder: (_, _, child) => UserBottomNav(child: child),
          routes: [
            GoRoute(
              path: '/user/home',
              builder: (_, _) => const UserHomePage(),
            ),
            GoRoute(
              path: '/user/all-pgs',
              builder: (_, _) => const AllPGsPage(),
            ),
            GoRoute(
              path: '/user/favourites',
              builder: (_, _) => const FavouritesPage(),
            ),
            GoRoute(
              path: '/user/profile',
              builder: (_, _) => const UserProfilePage(),
            ),
          ],
        ),
        GoRoute(
          path: '/user/pg-details/:id',
          builder: (_, state) => PGDetailsPage(
            pgId: state.pathParameters['id'] ?? '',
            initialPg: state.extra is PGModel ? state.extra as PGModel : null,
          ),
        ),
        GoRoute(
          path: '/user/compare',
          builder: (_, state) => ComparePage(
            initialPgs: state.extra is List<PGModel>
                ? state.extra as List<PGModel>
                : null,
          ),
        ),
        ShellRoute(
          builder: (_, _, child) => OwnerBottomNav(child: child),
          routes: [
            GoRoute(
              path: '/owner/home',
              builder: (_, _) => const OwnerDashboardPage(),
            ),
            GoRoute(
              path: '/owner/favourites',
              builder: (_, _) => const OwnerFavouritesPage(),
            ),
            GoRoute(
              path: '/owner/profile',
              builder: (_, _) => const OwnerProfilePage(),
            ),
          ],
        ),
        GoRoute(path: '/owner/add-pg', builder: (_, _) => const AddPGPage()),
        GoRoute(
          path: '/owner/edit-pg/:id',
          builder: (_, state) => EditPGPage(
            pgId: state.pathParameters['id'] ?? '',
            initialPg: state.extra is PGModel ? state.extra as PGModel : null,
          ),
        ),
      ],
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
