import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/core/services/location/location_service.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'pg_details_event.dart';
import 'pg_details_state.dart';

class PGDetailsBloc extends Bloc<PGDetailsEvent, PGDetailsState> {
  final PGRepository repository;
  StreamSubscription<UserModel?>? _userSub;

  PGDetailsBloc(this.repository) : super(const PGDetailsState()) {
    on<PGDetailsStarted>(_onStarted);
    on<PGDetailsToggleFavouriteRequested>(_onToggleFavourite);
    on<PGDetailsFavouriteStatusUpdated>(_onFavUpdated);
  }

  Future<void> _onStarted(
    PGDetailsStarted event,
    Emitter<PGDetailsState> emit,
  ) async {
    emit(PGDetailsState(pg: event.initialPg, loading: event.initialPg == null));

    await _userSub?.cancel();
    if (event.uid.isNotEmpty) {
      _userSub = repository.streamUserProfile(event.uid).listen(
        (user) {
          final fav = user?.favouritePgIds.contains(event.pgId) ?? false;
          add(PGDetailsFavouriteStatusUpdated(fav));
        },
        onError: (_) {},
      );
    }

    try {
      var pg = (await repository
              .getPGById(event.pgId)
              .timeout(const Duration(seconds: 12))) ??
          event.initialPg;

      if (pg != null && !pg.hasCoordinates && pg.address.trim().isNotEmpty) {
        final resolved = await LocationService.searchPlace(
          pg.address,
        ).timeout(const Duration(seconds: 4), onTimeout: () => null);
        if (resolved != null) {
          pg = pg.copyWith(
            latitude: resolved.latitude,
            longitude: resolved.longitude,
            area: pg.area.isEmpty ? resolved.area : pg.area,
          );
        }
      }

      emit(state.copyWith(pg: pg, loading: false));
    } catch (_) {
      emit(state.copyWith(loading: false));
    }
  }

  Future<void> _onToggleFavourite(
    PGDetailsToggleFavouriteRequested event,
    Emitter<PGDetailsState> emit,
  ) async {
    if (event.uid.isEmpty) return;
    await repository.toggleFavourite(uid: event.uid, pgId: event.pgId);
  }

  void _onFavUpdated(
    PGDetailsFavouriteStatusUpdated event,
    Emitter<PGDetailsState> emit,
  ) {
    emit(state.copyWith(isFavourite: event.isFavourite));
  }

  @override
  Future<void> close() async {
    await _userSub?.cancel();
    return super.close();
  }
}
