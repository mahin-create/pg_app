import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class PGDetailsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class PGDetailsStarted extends PGDetailsEvent {
  final String pgId;
  final String uid;
  final PGModel? initialPg;

  PGDetailsStarted({required this.pgId, required this.uid, this.initialPg});

  @override
  List<Object?> get props => [pgId, uid, initialPg];
}

class PGDetailsToggleFavouriteRequested extends PGDetailsEvent {
  final String uid;
  final String pgId;

  PGDetailsToggleFavouriteRequested({required this.uid, required this.pgId});

  @override
  List<Object?> get props => [uid, pgId];
}

class PGDetailsFavouriteStatusUpdated extends PGDetailsEvent {
  final bool isFavourite;
  PGDetailsFavouriteStatusUpdated(this.isFavourite);
  @override
  List<Object?> get props => [isFavourite];
}
