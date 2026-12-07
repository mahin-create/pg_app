import 'package:flutter_test/flutter_test.dart';
import 'package:pg_app/core/routing/app_router.dart';
import 'package:pg_app/features/auth/viewmodel/auth_state.dart';

void main() {
  group('AppRouter.redirectFor', () {
    test('shows splash while authentication is being checked', () {
      expect(AppRouter.redirectFor(AuthInitial(), '/'), '/splash');
      expect(AppRouter.redirectFor(AuthLoading(), '/user/home'), '/splash');
    });

    test('keeps auth forms visible while an auth request is loading', () {
      expect(AppRouter.redirectFor(AuthLoading(), '/login'), isNull);
      expect(AppRouter.redirectFor(AuthLoading(), '/register'), isNull);
    });

    test('sends signed-out users from splash or protected pages to login', () {
      expect(AppRouter.redirectFor(Unauthenticated(), '/splash'), '/login');
      expect(AppRouter.redirectFor(Unauthenticated(), '/user/home'), '/login');
      expect(AppRouter.redirectFor(Unauthenticated(), '/owner/home'), '/login');
    });

    test('routes authenticated user to user home and prevents owner routes', () {
      final userAuth = Authenticated(
        uid: 'user-id',
        name: 'Test User',
        role: 'user',
      );

      expect(AppRouter.redirectFor(userAuth, '/splash'), '/user/home');
      expect(AppRouter.redirectFor(userAuth, '/login'), '/user/home');
      expect(AppRouter.redirectFor(userAuth, '/owner/home'), '/user/home');
      expect(AppRouter.redirectFor(userAuth, '/user/home'), isNull);
    });

    test('routes authenticated owner to owner home and prevents user routes', () {
      final ownerAuth = Authenticated(
        uid: 'owner-id',
        name: 'Test Owner',
        role: 'owner',
      );

      expect(AppRouter.redirectFor(ownerAuth, '/splash'), '/owner/home');
      expect(AppRouter.redirectFor(ownerAuth, '/login'), '/owner/home');
      expect(AppRouter.redirectFor(ownerAuth, '/user/home'), '/owner/home');
      expect(AppRouter.redirectFor(ownerAuth, '/owner/home'), isNull);
    });
  });
}
