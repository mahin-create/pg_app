import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class AllPGsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AllPGsStarted extends AllPGsEvent {
  final String uid;
  AllPGsStarted(this.uid);
  @override
  List<Object?> get props => [uid];
}

class AllPGsSearchChanged extends AllPGsEvent {
  final String query;
  AllPGsSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class AllPGsGenderChanged extends AllPGsEvent {
  final String gender;
  AllPGsGenderChanged(this.gender);
  @override
  List<Object?> get props => [gender];
}

class AllPGsAcChanged extends AllPGsEvent {
  final String acFilter;
  AllPGsAcChanged(this.acFilter);
  @override
  List<Object?> get props => [acFilter];
}

class AllPGsFoodChanged extends AllPGsEvent {
  final String foodFilter;
  AllPGsFoodChanged(this.foodFilter);
  @override
  List<Object?> get props => [foodFilter];
}

class AllPGsSharingToggled extends AllPGsEvent {
  final String sharingOption;
  AllPGsSharingToggled(this.sharingOption);
  @override
  List<Object?> get props => [sharingOption];
}

class AllPGsRentRangeChanged extends AllPGsEvent {
  final RangeValues range;
  AllPGsRentRangeChanged(this.range);
  @override
  List<Object?> get props => [range];
}

class AllPGsSortChanged extends AllPGsEvent {
  final String sortBy;
  AllPGsSortChanged(this.sortBy);
  @override
  List<Object?> get props => [sortBy];
}

class AllPGsFiltersReset extends AllPGsEvent {}

class AllPGsToggleMapRequested extends AllPGsEvent {}

class AllPGsToggleFavouriteRequested extends AllPGsEvent {
  final String uid;
  final String pgId;
  AllPGsToggleFavouriteRequested({required this.uid, required this.pgId});
  @override
  List<Object?> get props => [uid, pgId];
}

class AllPGsListUpdated extends AllPGsEvent {
  final List<PGModel> pgs;
  AllPGsListUpdated(this.pgs);
  @override
  List<Object?> get props => [pgs];
}

class AllPGsFavouritesUpdated extends AllPGsEvent {
  final List<String> favouritePgIds;
  AllPGsFavouritesUpdated(this.favouritePgIds);
  @override
  List<Object?> get props => [favouritePgIds];
}
