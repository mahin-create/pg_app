import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class FavouritesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FavouritesStarted extends FavouritesEvent {
  final String uid;
  FavouritesStarted(this.uid);
  @override
  List<Object?> get props => [uid];
}

class FavouritesRemoveRequested extends FavouritesEvent {
  final String uid;
  final String pgId;
  FavouritesRemoveRequested({required this.uid, required this.pgId});
  @override
  List<Object?> get props => [uid, pgId];
}

class FavouritesDataUpdated extends FavouritesEvent {
  final List<PGModel> allPgs;
  final List<String> favIds;
  FavouritesDataUpdated({required this.allPgs, required this.favIds});
  @override
  List<Object?> get props => [allPgs, favIds];
}
