import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/notifications/notification_service.dart';
import 'package:pg_app/features/auth/model/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<AuthCheckEvent>(_onCheck);
    on<AuthLoginEvent>(_onLogin);
    on<AuthRegisterUserEvent>(_onRegisterUser);
    on<AuthRegisterOwnerEvent>(_onRegisterOwner);
    on<AuthForgotPasswordEvent>(_onForgotPassword);
    on<AuthLogoutEvent>(_onLogout);
  }

  Future<void> _onCheck(AuthCheckEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      final user = repository.currentUser;
      if (user == null) {
        emit(Unauthenticated());
        return;
      }

      final profile = await repository.getUserProfile(user.uid);
      if (profile == null) {
        await repository.signOut();
        emit(Unauthenticated());
        return;
      }

      emit(
        Authenticated(
          uid: user.uid,
          name: profile.name,
          role: profile.role,
        ),
      );
      unawaited(
        NotificationService.instance.configureRoleNotifications(profile.role),
      );
    } catch (e) {
      emit(AuthError(_message(e)));
    }
  }

  Future<void> _onLogin(AuthLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      final profile = await repository.signIn(
        email: event.email,
        password: event.password,
        expectedRole: event.role,
      );

      emit(
        Authenticated(
          uid: profile.uid,
          name: profile.name,
          role: profile.role,
        ),
      );
      unawaited(
        NotificationService.instance.configureRoleNotifications(profile.role),
      );
    } catch (e) {
      emit(AuthError(_message(e)));
    }
  }

  Future<void> _onRegisterUser(
    AuthRegisterUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final saved = await repository.signUpUser(
        userModel: event.user,
        password: event.password,
      );

      emit(
        Authenticated(
          uid: saved.uid,
          name: saved.name,
          role: saved.role,
        ),
      );
      unawaited(
        NotificationService.instance.configureRoleNotifications(saved.role),
      );
    } catch (e) {
      emit(AuthError(_message(e)));
    }
  }

  Future<void> _onRegisterOwner(
    AuthRegisterOwnerEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final saved = await repository.signUpOwner(
        ownerModel: event.owner,
        password: event.password,
        initialPg: event.initialPg,
        photoFiles: event.photoFiles,
      );

      emit(
        Authenticated(
          uid: saved.uid,
          name: saved.name,
          role: saved.role,
        ),
      );
      unawaited(
        NotificationService.instance.configureRoleNotifications(saved.role),
      );
    } catch (e) {
      emit(AuthError(_message(e)));
    }
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await repository.sendPasswordResetEmail(event.email);
      emit(AuthPasswordResetSent(event.email));
    } catch (e) {
      if (e.toString().contains('invalid-email')) {
        emit(AuthError('Enter a valid email address.'));
      } else {
        emit(AuthError('Unable to process request. Please try again.'));
      }
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      await NotificationService.instance.onSignOut();
      await repository.signOut();
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(_message(e)));
    }
  }

  String _message(Object error) {
    final text = error.toString();

    if (text.contains('email-already-in-use')) {
      return 'This email is already registered.';
    }
    if (text.contains('invalid-credential') ||
        text.contains('wrong-password') ||
        text.contains('user-not-found')) {
      return 'Invalid email or password.';
    }
    if (text.contains('weak-password')) {
      return 'Password is too weak (use at least 6 characters).';
    }
    if (text.contains('network-request-failed')) {
      return 'Network error. Please check your internet connection.';
    }

    if (text.contains('TimeoutException')) {
      return 'Request timed out. Please check your internet connection and Firestore setup.';
    }
    if (text.contains('permission-denied')) {
      return 'Database permission denied. Check Firestore rules.';
    }

    return text.replaceFirst('Exception: ', '');
  }
}
