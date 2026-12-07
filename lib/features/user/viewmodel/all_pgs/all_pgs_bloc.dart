import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'all_pgs_event.dart';
import 'all_pgs_state.dart';

class AllPGsBloc extends Bloc<AllPGsEvent, AllPGsState> {
  final PGRepository repository;
  StreamSubscription<List<PGModel>>? _pgSub;
  StreamSubscription<UserModel?>? _userSub;

  AllPGsBloc(this.repository) : super(const AllPGsState()) {
    on<AllPGsStarted>(_onStarted);
    on<AllPGsSearchChanged>(_onSearchChanged);
    on<AllPGsGenderChanged>(_onGenderChanged);
    on<AllPGsAcChanged>(_onAcChanged);
    on<AllPGsFoodChanged>(_onFoodChanged);
    on<AllPGsSharingToggled>(_onSharingToggled);
    on<AllPGsRentRangeChanged>(_onRentRangeChanged);
    on<AllPGsSortChanged>(_onSortChanged);
    on<AllPGsFiltersReset>(_onFiltersReset);
    on<AllPGsToggleMapRequested>(_onToggleMap);
    on<AllPGsToggleFavouriteRequested>(_onToggleFavourite);
    on<AllPGsListUpdated>(_onListUpdated);
    on<AllPGsFavouritesUpdated>(_onFavouritesUpdated);
  }

  Future<void> _onStarted(
    AllPGsStarted event,
    Emitter<AllPGsState> emit,
  ) async {
    await _pgSub?.cancel();
    await _userSub?.cancel();

    _pgSub = repository.getAllPGs().listen(
      (pgs) => add(AllPGsListUpdated(pgs)),
      onError: (_) => add(AllPGsListUpdated(const [])),
    );

    if (event.uid.isNotEmpty) {
      _userSub = repository.streamUserProfile(event.uid).listen(
        (user) {
          add(AllPGsFavouritesUpdated(user?.favouritePgIds ?? const []));
        },
        onError: (_) {},
      );
    }
  }

  void _onSearchChanged(AllPGsSearchChanged event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(searchQuery: event.query);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onGenderChanged(AllPGsGenderChanged event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(selectedGender: event.gender);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onAcChanged(AllPGsAcChanged event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(acFilter: event.acFilter);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onFoodChanged(AllPGsFoodChanged event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(foodFilter: event.foodFilter);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onSharingToggled(
    AllPGsSharingToggled event,
    Emitter<AllPGsState> emit,
  ) {
    final updated = Set<String>.from(state.selectedSharing);
    if (updated.contains(event.sharingOption)) {
      updated.remove(event.sharingOption);
    } else {
      updated.add(event.sharingOption);
    }
    final next = state.copyWith(selectedSharing: updated);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onRentRangeChanged(
    AllPGsRentRangeChanged event,
    Emitter<AllPGsState> emit,
  ) {
    final next = state.copyWith(
      rentRange: event.range,
      rentFilterActive: true,
    );
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onSortChanged(AllPGsSortChanged event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(sortBy: event.sortBy);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onFiltersReset(AllPGsFiltersReset event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(
      searchQuery: '',
      selectedGender: 'All',
      acFilter: 'All',
      foodFilter: 'All',
      selectedSharing: const {},
      rentRange: const RangeValues(2000, 30000),
      rentFilterActive: false,
      sortBy: 'Newest',
    );
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onToggleMap(
    AllPGsToggleMapRequested event,
    Emitter<AllPGsState> emit,
  ) {
    emit(state.copyWith(showMap: !state.showMap));
  }

  Future<void> _onToggleFavourite(
    AllPGsToggleFavouriteRequested event,
    Emitter<AllPGsState> emit,
  ) async {
    if (event.uid.isEmpty) return;
    await repository.toggleFavourite(uid: event.uid, pgId: event.pgId);
  }

  void _onListUpdated(AllPGsListUpdated event, Emitter<AllPGsState> emit) {
    final next = state.copyWith(allPgs: event.pgs, loading: false);
    emit(next.copyWith(filteredPgs: _filter(next)));
  }

  void _onFavouritesUpdated(
    AllPGsFavouritesUpdated event,
    Emitter<AllPGsState> emit,
  ) {
    emit(state.copyWith(favouritePgIds: event.favouritePgIds));
  }

  List<PGModel> _filter(AllPGsState s) {
    final q = s.searchQuery.trim().toLowerCase();
    final filtered = s.allPgs.where((pg) {
      if (q.isNotEmpty) {
        final text =
            '${pg.name} ${pg.address} ${pg.area} ${pg.features.join(' ')}'
                .toLowerCase();
        if (!text.contains(q)) return false;
      }

      if (s.selectedGender != 'All' &&
          pg.gender.toLowerCase() != s.selectedGender.toLowerCase()) {
        return false;
      }

      if (s.acFilter == 'AC' && !pg.ac) return false;
      if (s.acFilter == 'Non-AC' && pg.ac) return false;

      if (s.foodFilter == 'With Food' && !pg.food) return false;
      if (s.foodFilter == 'Without Food' && pg.food) return false;

      if (s.selectedSharing.isNotEmpty &&
          !pg.sharing.any(s.selectedSharing.contains)) {
        return false;
      }

      if (s.rentFilterActive &&
          (pg.maxRent < s.rentRange.start || pg.minRent > s.rentRange.end)) {
        return false;
      }

      return true;
    }).toList();

    if (s.sortBy == 'Rent Low') {
      filtered.sort((a, b) => a.minRent.compareTo(b.minRent));
    } else if (s.sortBy == 'Rent High') {
      filtered.sort((a, b) => b.minRent.compareTo(a.minRent));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  @override
  Future<void> close() async {
    await _pgSub?.cancel();
    await _userSub?.cancel();
    return super.close();
  }
}
