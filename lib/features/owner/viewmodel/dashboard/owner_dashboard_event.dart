import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class OwnerDashboardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class OwnerDashboardStarted extends OwnerDashboardEvent {
  final String ownerId;
  OwnerDashboardStarted(this.ownerId);
  @override
  List<Object?> get props => [ownerId];
}

class OwnerDashboardPGsUpdated extends OwnerDashboardEvent {
  final List<PGModel> pgs;
  OwnerDashboardPGsUpdated(this.pgs);
  @override
  List<Object?> get props => [pgs];
}

class OwnerDashboardDeletePGRequested extends OwnerDashboardEvent {
  final String pgId;
  OwnerDashboardDeletePGRequested(this.pgId);
  @override
  List<Object?> get props => [pgId];
}
