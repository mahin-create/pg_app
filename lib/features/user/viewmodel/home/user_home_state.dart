import 'package:equatable/equatable.dart';
import '../../../../core/services/location/location_service.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class NearbyPGItem extends Equatable {
  final PGModel pg;
  final double? distanceKm;

  const NearbyPGItem({required this.pg, this.distanceKm});

  @override
  List<Object?> get props => [pg, distanceKm];
}

class UserHomeState extends Equatable {
  final List<PGModel> allPgs;
  final List<NearbyPGItem> nearbyPgs;
  final List<String> favouritePgIds;
  final ResolvedLocation? activeLocation;
  final String? manualQuery;
  final bool loadingPgs;
  final bool detectingLocation;
  final bool showMap;
  final LocationStatus? locationStatus;
  final bool shouldOpenLocationSettings;
  final String? error;

  const UserHomeState({
    this.allPgs = const [],
    this.nearbyPgs = const [],
    this.favouritePgIds = const [],
    this.activeLocation,
    this.manualQuery,
    this.loadingPgs = true,
    this.detectingLocation = true,
    this.showMap = false,
    this.locationStatus,
    this.shouldOpenLocationSettings = false,
    this.error,
  });

  String get locationDisplay => detectingLocation
      ? 'Detecting current location...'
      : (activeLocation?.label ??
            manualQuery ??
            (error != null && error!.isNotEmpty
                ? error!
                : 'Location unavailable'));

  UserHomeState copyWith({
    List<PGModel>? allPgs,
    List<NearbyPGItem>? nearbyPgs,
    List<String>? favouritePgIds,
    ResolvedLocation? activeLocation,
    bool clearLocation = false,
    String? manualQuery,
    bool clearManualQuery = false,
    bool? loadingPgs,
    bool? detectingLocation,
    bool? showMap,
    LocationStatus? locationStatus,
    bool clearLocationStatus = false,
    bool? shouldOpenLocationSettings,
    String? error,
    bool clearError = false,
  }) {
    return UserHomeState(
      allPgs: allPgs ?? this.allPgs,
      nearbyPgs: nearbyPgs ?? this.nearbyPgs,
      favouritePgIds: favouritePgIds ?? this.favouritePgIds,
      activeLocation: clearLocation
          ? null
          : (activeLocation ?? this.activeLocation),
      manualQuery: clearManualQuery ? null : (manualQuery ?? this.manualQuery),
      loadingPgs: loadingPgs ?? this.loadingPgs,
      detectingLocation: detectingLocation ?? this.detectingLocation,
      showMap: showMap ?? this.showMap,
      locationStatus: clearLocationStatus
          ? null
          : (locationStatus ?? this.locationStatus),
      shouldOpenLocationSettings:
          shouldOpenLocationSettings ?? this.shouldOpenLocationSettings,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        allPgs,
        nearbyPgs,
        favouritePgIds,
        activeLocation,
        manualQuery,
        loadingPgs,
        detectingLocation,
        showMap,
        locationStatus,
        shouldOpenLocationSettings,
        error,
      ];
}
