import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/user_model.dart';

enum ProfileStatus { initial, loading, loaded, saving, saved, error }

class UserProfileState extends Equatable {
  final UserModel? user;
  final ProfileStatus status;
  final String? error;

  const UserProfileState({
    this.user,
    this.status = ProfileStatus.initial,
    this.error,
  });

  UserProfileState copyWith({
    UserModel? user,
    ProfileStatus? status,
    String? error,
  }) {
    return UserProfileState(
      user: user ?? this.user,
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [user, status, error];
}
