import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/location/location_service.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'user_home_event.dart';
import 'user_home_state.dart';

class UserHomeBloc extends Bloc<UserHomeEvent, UserHomeState> {
  final PGRepository repository;
  StreamSubscription<List<PGModel>>? _pgSub;
  StreamSubscription<UserModel?>? _userSub;

  UserHomeBloc(this.repository) : super(const UserHomeState()) {
    on<UserHomeStarted>(_onStarted);
    on<UserHomeDetectGpsRequested>(_onDetectGps);
    on<UserHomeSearchLocationRequested>(_onSearchLocation);
    on<UserHomeSetLocationRequested>(_onSetLocation);
    on<UserHomeToggleMapRequested>(_onToggleMap);
    on<UserHomeToggleFavouriteRequested>(_onToggleFavourite);
    on<UserHomePgsUpdated>(_onPgsUpdated);
    on<UserHomeFavouritesUpdated>(_onFavouritesUpdated);
  }

  Future<void> _onStarted(
    UserHomeStarted event,
    Emitter<UserHomeState> emit,
  ) async {
    await _pgSub?.cancel();
    await _userSub?.cancel();

    _pgSub = repository.getAllPGs().listen(
      (pgs) => add(UserHomePgsUpdated(pgs)),
      onError: (_) => add(UserHomePgsUpdated(const [])),
    );

    if (event.uid.isNotEmpty) {
      _userSub = repository.streamUserProfile(event.uid).listen(
        (user) {
          add(UserHomeFavouritesUpdated(user?.favouritePgIds ?? const []));
        },
        onError: (_) {},
      );
    }

    add(UserHomeDetectGpsRequested());
  }

  Future<void> _onDetectGps(
    UserHomeDetectGpsRequested event,
    Emitter<UserHomeState> emit,
  ) async {
    emit(
      state.copyWith(
        detectingLocation: true,
        clearManualQuery: true,
        clearLocationStatus: true,
        shouldOpenLocationSettings: false,
        clearError: true,
      ),
    );
    final result = await LocationService.detectCurrentLocationWithStatus();
    final nearby = _computeNearby(state.allPgs, result.location, null);
    final shouldRedirect =
        event.openSettingsIfDisabled &&
        (result.status == LocationStatus.serviceDisabled ||
            result.status == LocationStatus.permissionDeniedForever);
    emit(
      state.copyWith(
        activeLocation: result.location,
        clearLocation: result.location == null,
        detectingLocation: false,
        nearbyPgs: nearby,
        locationStatus: result.status,
        shouldOpenLocationSettings: shouldRedirect,
        error: result.message,
        clearError: result.message == null,
      ),
    );
  }

  Future<void> _onSearchLocation(
    UserHomeSearchLocationRequested event,
    Emitter<UserHomeState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;

    emit(state.copyWith(detectingLocation: true));
    final resolved = await LocationService.searchPlace(query);
    final active =
        resolved ??
        ResolvedLocation(
          latitude: 0,
          longitude: 0,
          label: query,
          area: query.split(',').first.trim(),
        );
    final nearby = _computeNearby(state.allPgs, active, query);
    emit(
      state.copyWith(
        activeLocation: active,
        manualQuery: query,
        detectingLocation: false,
        nearbyPgs: nearby,
        locationStatus: LocationStatus.success,
        clearError: true,
      ),
    );
  }

  void _onSetLocation(
    UserHomeSetLocationRequested event,
    Emitter<UserHomeState> emit,
  ) {
    final query = event.manualQuery ?? event.location.area;
    final nearby = _computeNearby(state.allPgs, event.location, query);
    emit(
      state.copyWith(
        activeLocation: event.location,
        manualQuery: query,
        detectingLocation: false,
        nearbyPgs: nearby,
        locationStatus: LocationStatus.success,
        clearError: true,
      ),
    );
  }

  void _onToggleMap(
    UserHomeToggleMapRequested event,
    Emitter<UserHomeState> emit,
  ) {
    emit(state.copyWith(showMap: !state.showMap));
  }

  Future<void> _onToggleFavourite(
    UserHomeToggleFavouriteRequested event,
    Emitter<UserHomeState> emit,
  ) async {
    if (event.uid.isEmpty) return;
    await repository.toggleFavourite(uid: event.uid, pgId: event.pgId);
  }

  void _onPgsUpdated(
    UserHomePgsUpdated event,
    Emitter<UserHomeState> emit,
  ) {
    final nearby = _computeNearby(
      event.pgs,
      state.activeLocation,
      state.manualQuery,
    );
    emit(
      state.copyWith(
        allPgs: event.pgs,
        nearbyPgs: nearby,
        loadingPgs: false,
      ),
    );
  }

  void _onFavouritesUpdated(
    UserHomeFavouritesUpdated event,
    Emitter<UserHomeState> emit,
  ) {
    emit(state.copyWith(favouritePgIds: event.favouritePgIds));
  }

  List<NearbyPGItem> _computeNearby(
    List<PGModel> allPgs,
    ResolvedLocation? loc,
    String? manualQuery,
  ) {
    final query = (manualQuery ?? loc?.area ?? '').trim().toLowerCase();
    final hasCoords =
        loc != null && !(loc.latitude == 0 && loc.longitude == 0);

    if (loc == null && query.isEmpty) {
      return const [];
    }

    final matched = <NearbyPGItem>[];
    for (final pg in allPgs) {
      double? km;
      bool matchesDistance = false;
      if (hasCoords && pg.hasCoordinates) {
        km = LocationService.distanceInKm(
          loc.latitude,
          loc.longitude,
          pg.latitude!,
          pg.longitude!,
        );
        if (km <= 15.0) {
          matchesDistance = true;
        }
      }

      bool matchesText = false;
      if (query.isNotEmpty) {
        final tokens = query
            .split(RegExp(r'[,\s]+'))
            .where((t) => t.length >= 3)
            .toList();
        final haystack = '${pg.address} ${pg.area} ${pg.name}'.toLowerCase();
        if (tokens.any((token) => haystack.contains(token))) {
          matchesText = true;
        }
      }

      if (matchesDistance || matchesText) {
        matched.add(NearbyPGItem(pg: pg, distanceKm: km));
      }
    }

    matched.sort((a, b) {
      if (a.distanceKm != null && b.distanceKm != null) {
        return a.distanceKm!.compareTo(b.distanceKm!);
      }
      if (a.distanceKm != null) return -1;
      if (b.distanceKm != null) return 1;
      return b.pg.createdAt.compareTo(a.pg.createdAt);
    });
    return matched;
  }

  @override
  Future<void> close() async {
    await _pgSub?.cancel();
    await _userSub?.cancel();
    return super.close();
  }
}
