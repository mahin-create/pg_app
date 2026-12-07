import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckEvent extends AuthEvent {}

class AuthLoginEvent extends AuthEvent {
  final String email;
  final String password;
  final String role;

  AuthLoginEvent({
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  List<Object?> get props => [email, password, role];
}

class AuthRegisterUserEvent extends AuthEvent {
  final UserModel user;
  final String password;

  AuthRegisterUserEvent({required this.user, required this.password});

  @override
  List<Object?> get props => [user.email, password];
}

class AuthRegisterOwnerEvent extends AuthEvent {
  final UserModel owner;
  final String password;
  final PGModel initialPg;
  final List<XFile> photoFiles;

  AuthRegisterOwnerEvent({
    required this.owner,
    required this.password,
    required this.initialPg,
    this.photoFiles = const [],
  });

  @override
  List<Object?> get props => [owner.email, initialPg.name, password];
}

class AuthForgotPasswordEvent extends AuthEvent {
  final String email;

  AuthForgotPasswordEvent(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthLogoutEvent extends AuthEvent {}
