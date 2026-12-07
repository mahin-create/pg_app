import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class ResolvedLocation {
  final double latitude;
  final double longitude;
  final String label;
  final String area;
  final bool isCurrentGps;

  const ResolvedLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.area,
    this.isCurrentGps = false,
  });
}

enum LocationStatus {
  success,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  unavailable,
}

class LocationResult {
  final ResolvedLocation? location;
  final LocationStatus status;
  final String? message;

  const LocationResult({
    this.location,
    required this.status,
    this.message,
  });
}

class LocationService {
  LocationService._();

  static final Geocoding _geocoding = Geocoding();

  static Future<ResolvedLocation?> detectCurrentLocation() async {
    final result = await detectCurrentLocationWithStatus();
    return result.location;
  }

  static Future<LocationResult> detectCurrentLocationWithStatus() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(
          status: LocationStatus.permissionDenied,
          message: 'Location permission denied. Please allow location access.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.permissionDeniedForever,
          message:
              'Location permission permanently denied. Enable it in App Settings.',
        );
      }

      Position? pos;
      try {
        // Calling getCurrentPosition directly lets Android Google Play Services
        // show the in-app "Turn on device location" dialog automatically.
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } on LocationServiceDisabledException {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message: 'Location / GPS is turned off. Please enable GPS.',
        );
      } catch (_) {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          return const LocationResult(
            status: LocationStatus.serviceDisabled,
            message: 'Location / GPS is turned off. Please enable GPS.',
          );
        }
        pos = await Geolocator.getLastKnownPosition();
      }

      if (pos == null) {
        return const LocationResult(
          status: LocationStatus.unavailable,
          message: 'Could not get current GPS coordinates. Try again outdoors.',
        );
      }

      final resolved = await reverseGeocode(
        pos.latitude,
        pos.longitude,
        isCurrentGps: true,
      );
      return LocationResult(
        location: resolved,
        status: LocationStatus.success,
      );
    } catch (_) {
      return const LocationResult(
        status: LocationStatus.unavailable,
        message: 'Unable to detect current location.',
      );
    }
  }

  static Future<ResolvedLocation> reverseGeocode(
    double lat,
    double lng, {
    bool isCurrentGps = false,
  }) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
          if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
          if ((p.subAdministrativeArea ?? '').trim().isNotEmpty &&
              (p.locality ?? '').trim().isEmpty)
            p.subAdministrativeArea!.trim(),
          if ((p.administrativeArea ?? '').trim().isNotEmpty)
            p.administrativeArea!.trim(),
        ];
        final label = parts.isNotEmpty
            ? parts.toSet().join(', ')
            : '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
        final area = (p.subLocality ?? '').trim().isNotEmpty
            ? p.subLocality!.trim()
            : ((p.locality ?? '').trim().isNotEmpty
                  ? p.locality!.trim()
                  : (p.subAdministrativeArea ?? '').trim());
        return ResolvedLocation(
          latitude: lat,
          longitude: lng,
          label: label,
          area: area,
          isCurrentGps: isCurrentGps,
        );
      }
    } catch (_) {}

    return ResolvedLocation(
      latitude: lat,
      longitude: lng,
      label: '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
      area: '',
      isCurrentGps: isCurrentGps,
    );
  }

  static Future<ResolvedLocation?> searchPlace(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    try {
      final locations = await _geocoding.locationFromAddress(trimmed);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final rev = await reverseGeocode(loc.latitude, loc.longitude);
        return ResolvedLocation(
          latitude: loc.latitude,
          longitude: loc.longitude,
          label: rev.label.contains(RegExp(r'^\d+\.\d+,')) ? trimmed : rev.label,
          area: rev.area.isNotEmpty ? rev.area : trimmed.split(',').first.trim(),
          isCurrentGps: false,
        );
      }
    } catch (_) {}
    return null;
  }

  static double distanceInKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final meters = Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
    return meters / 1000.0;
  }

  static Future<void> openAppSettings() => Geolocator.openAppSettings();
  static Future<void> openLocationSettings() =>
      Geolocator.openLocationSettings();
}
