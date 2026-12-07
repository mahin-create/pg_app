import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

enum OwnerPGFormStatus {
  initial,
  loading,
  ready,
  submitting,
  success,
  deleted,
  error,
}

class OwnerPGFormState extends Equatable {
  final OwnerPGFormStatus status;
  final PGModel? pg;
  final String? error;

  const OwnerPGFormState({
    this.status = OwnerPGFormStatus.initial,
    this.pg,
    this.error,
  });

  OwnerPGFormState copyWith({
    OwnerPGFormStatus? status,
    PGModel? pg,
    String? error,
  }) {
    return OwnerPGFormState(
      status: status ?? this.status,
      pg: pg ?? this.pg,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, pg, error];
}
