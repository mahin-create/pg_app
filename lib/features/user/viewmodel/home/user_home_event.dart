import 'package:equatable/equatable.dart';
import '../../../../core/services/location/location_service.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class UserHomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserHomeStarted extends UserHomeEvent {
  final String uid;
  UserHomeStarted(this.uid);
  @override
  List<Object?> get props => [uid];
}

class UserHomeDetectGpsRequested extends UserHomeEvent {
  final bool openSettingsIfDisabled;
  UserHomeDetectGpsRequested({this.openSettingsIfDisabled = false});
  @override
  List<Object?> get props => [openSettingsIfDisabled];
}

class UserHomeSearchLocationRequested extends UserHomeEvent {
  final String query;
  UserHomeSearchLocationRequested(this.query);
  @override
  List<Object?> get props => [query];
}

class UserHomeSetLocationRequested extends UserHomeEvent {
  final ResolvedLocation location;
  final String? manualQuery;
  UserHomeSetLocationRequested(this.location, {this.manualQuery});
  @override
  List<Object?> get props => [location, manualQuery];
}

class UserHomeToggleMapRequested extends UserHomeEvent {}

class UserHomeToggleFavouriteRequested extends UserHomeEvent {
  final String uid;
  final String pgId;
  UserHomeToggleFavouriteRequested({required this.uid, required this.pgId});
  @override
  List<Object?> get props => [uid, pgId];
}

class UserHomePgsUpdated extends UserHomeEvent {
  final List<PGModel> pgs;
  UserHomePgsUpdated(this.pgs);
  @override
  List<Object?> get props => [pgs];
}

class UserHomeFavouritesUpdated extends UserHomeEvent {
  final List<String> favouritePgIds;
  UserHomeFavouritesUpdated(this.favouritePgIds);
  @override
  List<Object?> get props => [favouritePgIds];
}
