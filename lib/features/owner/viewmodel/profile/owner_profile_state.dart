import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/user_model.dart';

enum OwnerProfileStatus { initial, loading, loaded, saving, saved, error }

class OwnerProfileState extends Equatable {
  final UserModel? owner;
  final OwnerProfileStatus status;
  final String? error;

  const OwnerProfileState({
    this.owner,
    this.status = OwnerProfileStatus.initial,
    this.error,
  });

  OwnerProfileState copyWith({
    UserModel? owner,
    OwnerProfileStatus? status,
    String? error,
  }) {
    return OwnerProfileState(
      owner: owner ?? this.owner,
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [owner, status, error];
}
