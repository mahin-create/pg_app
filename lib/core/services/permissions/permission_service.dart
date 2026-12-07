import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/notification_service.dart';

class PermissionService {
  PermissionService._();

  static const String _startupDoneKey = 'startup_permissions_requested_v1';
  static const MethodChannel _channel = MethodChannel(
    'com.example.pg_app/permissions',
  );

  static bool _startupRunning = false;

  /// Requests Notification and Location permissions sequentially on first open.
  static Future<void> requestStartupPermissions() async {
    if (kIsWeb || _startupRunning) return;
    _startupRunning = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyAsked = prefs.getBool(_startupDoneKey) ?? false;
      if (alreadyAsked) return;

      // 1. Ask Notification permission first
      await NotificationService.instance.requestPermissions().timeout(
        const Duration(seconds: 20),
        onTimeout: () {},
      );

      // 2. Then ask Location permission sequentially so Android displays both prompts
      try {
        final current = await Geolocator.checkPermission();
        if (current == LocationPermission.denied) {
          await Geolocator.requestPermission().timeout(
            const Duration(seconds: 20),
            onTimeout: () => LocationPermission.denied,
          );
        }
      } catch (e) {
        debugPrint('Startup location permission error: $e');
      }

      await prefs.setBool(_startupDoneKey, true);
    } catch (e) {
      debugPrint('Startup permissions warning: $e');
    } finally {
      _startupRunning = false;
    }
  }

  /// Requests Files / Photos permission when a PG Owner clicks image upload.
  /// Never called for regular User accounts.
  static Future<bool> requestMediaPermissionForOwner() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final granted = await _channel.invokeMethod<bool>(
        'requestMediaPermission',
      );
      return granted ?? true;
    } catch (e) {
      debugPrint('Media permission check warning: $e');
      return true;
    }
  }
}
