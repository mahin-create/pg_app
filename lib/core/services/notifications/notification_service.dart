import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:pg_app/shared/model/pg_model.dart';
import '../../constants/app_constants.dart';
import '../quotes/quote_service.dart';
import '../widget/home_widget_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handled by system notification tray when notification payload is present.
}

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final String? pgId;
  final DateTime timestamp;
  final bool isRead;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    this.pgId,
    required this.timestamp,
    this.isRead = false,
  });

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      title: title,
      body: body,
      pgId: pgId,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _dailyQuoteNotificationId = 1001;
  static const String _dailyQuoteChannelId = 'daily_quote_channel';
  static const String _newPgChannelId = 'new_pg_channel';
  static const String _seenPgIdsKey = 'seen_new_pg_ids';
  static const String _lastPgSeenAtKey = 'last_pg_seen_at_ms';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  final ValueNotifier<List<AppNotificationItem>> inbox =
      ValueNotifier<List<AppNotificationItem>>([]);

  void Function(String pgId)? _onOpenPg;
  VoidCallback? _onOpenHome;
  String? _pendingPgId;
  bool _pendingOpenHome = false;
  bool _initialized = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _newPgSub;
  DateTime _watchStartedAt = DateTime.now();
  final Set<String> _notifiedPgIds = {};

  Future<void> initialize({void Function(String pgId)? onOpenPg}) async {
    if (onOpenPg != null) {
      _onOpenPg = onOpenPg;
      if (_pendingPgId != null) {
        final pending = _pendingPgId!;
        _pendingPgId = null;
        _onOpenPg!(pending);
      }
    }

    if (_initialized) return;
    _initialized = true;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        _handlePayload(response.payload);
      },
    );

    await _createChannels();
    unawaited(_setupFcmListeners());
    unawaited(scheduleDailyQuoteNotification());
  }

  void setNavigationHandler(
    void Function(String pgId) handler, {
    VoidCallback? onOpenHome,
  }) {
    _onOpenPg = handler;
    _onOpenHome = onOpenHome;
    if (_pendingPgId != null) {
      final pending = _pendingPgId!;
      _pendingPgId = null;
      handler(pending);
    } else if (_pendingOpenHome && _onOpenHome != null) {
      _pendingOpenHome = false;
      _onOpenHome!();
    }
  }

  Future<void> _createChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;

    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        _dailyQuoteChannelId,
        'Daily Motivational Quote',
        description: 'Daily 8:00 AM motivational quote for students and owners',
        importance: Importance.high,
      ),
    );

    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        _newPgChannelId,
        'New PG Alerts',
        description: 'Notifications when a PG owner adds a new PG hostel',
        importance: Importance.max,
      ),
    );
  }

  Future<void> requestPermissions() async {
    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission().timeout(
        const Duration(seconds: 15),
      );
      await _fcm
          .requestPermission(alert: true, badge: true, sound: true)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Notification permission request error: $e');
    }
  }

  Future<void> _setupFcmListeners() async {
    try {
      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'New PG Added';
        final body = message.notification?.body ?? '';
        final pgId = message.data['pgId']?.toString();

        _addInboxItem(title: title, body: body, pgId: pgId);

        _localNotifications.show(
          id: DateTime.now().millisecondsSinceEpoch % 100000,
          title: title,
          body: body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _newPgChannelId,
              'New PG Alerts',
              channelDescription: 'New PG hostel announcements',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          payload: pgId != null && pgId.isNotEmpty ? 'pg:$pgId' : null,
        );
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final pgId = message.data['pgId']?.toString();
        if (pgId != null && pgId.isNotEmpty) {
          _dispatchOpenPg(pgId);
        }
      });

      final initialMessage = await _fcm
          .getInitialMessage()
          .timeout(const Duration(seconds: 4));
      if (initialMessage != null) {
        final pgId = initialMessage.data['pgId']?.toString();
        if (pgId != null && pgId.isNotEmpty) {
          _dispatchOpenPg(pgId);
        }
      }

      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        _handlePayload(launchDetails?.notificationResponse?.payload);
      }
    } catch (e) {
      debugPrint('FCM setup warning: $e');
    }
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    if (payload == 'daily_quote') {
      markDailyQuoteAsRead();
      _dispatchOpenHome();
      return;
    }
    if (payload.startsWith('pg:')) {
      final pgId = payload.substring(3);
      if (pgId.isNotEmpty) {
        _dispatchOpenPg(pgId);
      }
    }
  }

  void _dispatchOpenHome() {
    if (_onOpenHome != null) {
      _onOpenHome!();
    } else {
      _pendingOpenHome = true;
    }
  }

  void _dispatchOpenPg(String pgId) {
    markPgNotificationRead(pgId);
    if (_onOpenPg != null) {
      _onOpenPg!(pgId);
    } else {
      _pendingPgId = pgId;
    }
  }

  Future<void> configureRoleNotifications(String role) async {
    try {
      if (role == AppConstants.roleUser) {
        unawaited(
          _fcm
              .subscribeToTopic(AppConstants.fcmAllUsersTopic)
              .timeout(const Duration(seconds: 4))
              .catchError((_) {}),
        );
        await startWatchingNewPGs();
      } else {
        unawaited(
          _fcm
              .unsubscribeFromTopic(AppConstants.fcmAllUsersTopic)
              .timeout(const Duration(seconds: 4))
              .catchError((_) {}),
        );
        await stopWatchingNewPGs();
      }
    } catch (e) {
      debugPrint('Role notification configuration warning: $e');
    }
  }

  Future<void> onSignOut() async {
    try {
      unawaited(
        _fcm
            .unsubscribeFromTopic(AppConstants.fcmAllUsersTopic)
            .timeout(const Duration(seconds: 4))
            .catchError((_) {}),
      );
    } catch (_) {}
    await stopWatchingNewPGs();
  }

  Future<void> startWatchingNewPGs() async {
    await stopWatchingNewPGs();

    var seenIds = <String>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_seenPgIdsKey) ?? const [];
      seenIds = saved.toSet();
      _notifiedPgIds.addAll(seenIds);

      final lastSeenMs = prefs.getInt(_lastPgSeenAtKey);
      if (lastSeenMs != null) {
        _watchStartedAt = DateTime.fromMillisecondsSinceEpoch(lastSeenMs);
      } else {
        // Allow catching a PG added right before User logged in (e.g., 1-phone demo).
        _watchStartedAt = DateTime.now().subtract(const Duration(minutes: 2));
        await prefs.setInt(
          _lastPgSeenAtKey,
          _watchStartedAt.millisecondsSinceEpoch,
        );
      }
    } catch (_) {
      _watchStartedAt = DateTime.now().subtract(const Duration(minutes: 2));
    }

    _newPgSub = FirebaseFirestore.instance
        .collection('pgs')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .listen(
          (snapshot) async {
            if (snapshot.docs.isEmpty) return;
            final latestPg = PGModel.fromMap(
              snapshot.docs.first.id,
              snapshot.docs.first.data(),
            );
            await HomeWidgetService.syncWidget(latestPg: latestPg);

            var newestTimestamp = _watchStartedAt;
            for (final doc in snapshot.docs) {
              final pg = PGModel.fromMap(doc.id, doc.data());
              if (pg.createdAt.isAfter(_watchStartedAt) &&
                  !_notifiedPgIds.contains(pg.id)) {
                await showNewPgNotification(pg);
              }
              if (pg.createdAt.isAfter(newestTimestamp)) {
                newestTimestamp = pg.createdAt;
              }
            }

            if (newestTimestamp.isAfter(_watchStartedAt)) {
              _watchStartedAt = newestTimestamp;
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt(
                  _lastPgSeenAtKey,
                  newestTimestamp.millisecondsSinceEpoch,
                );
              } catch (_) {}
            }
          },
          onError: (Object e) {
            debugPrint('New PG watcher error: $e');
          },
        );
  }

  Future<void> stopWatchingNewPGs() async {
    await _newPgSub?.cancel();
    _newPgSub = null;
  }

  Future<void> showNewPgNotification(PGModel pg) async {
    _notifiedPgIds.add(pg.id);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _seenPgIdsKey,
        _notifiedPgIds.take(50).toList(),
      );
    } catch (_) {}

    final title = 'New PG Added';
    final body =
        'New PG added: ${pg.name} in ${pg.areaOrAddress} - ${pg.rentRangeLabel}';

    _addInboxItem(title: title, body: body, pgId: pg.id);

    try {
      await _localNotifications.show(
        id: pg.id.hashCode & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _newPgChannelId,
            'New PG Alerts',
            channelDescription: 'Notifications when a new PG is listed',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'pg:${pg.id}',
      );
    } catch (e) {
      debugPrint('Show new PG notification error: $e');
    }
  }

  Future<void> scheduleDailyQuoteNotification({
    int hour = 8,
    int minute = 0,
  }) async {
    try {
      final daily = QuoteService.getDailyQuote();
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _localNotifications.zonedSchedule(
        id: _dailyQuoteNotificationId,
        title: 'Daily Motivational Quote',
        body: daily.formatted,
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _dailyQuoteChannelId,
            'Daily Motivational Quote',
            channelDescription: 'Daily quote at 8:00 AM',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_quote',
      );
    } catch (e) {
      debugPrint('Schedule daily quote warning: $e');
    }
  }

  Future<void> showDailyQuoteNow() async {
    final daily = QuoteService.getDailyQuote();
    _addInboxItem(title: 'Daily Motivational Quote', body: daily.formatted);
    await _localNotifications.show(
      id: _dailyQuoteNotificationId + 1,
      title: 'Daily Motivational Quote',
      body: daily.formatted,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _dailyQuoteChannelId,
          'Daily Motivational Quote',
          channelDescription: 'Daily quote notification',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: 'daily_quote',
    );
  }

  void markPgNotificationRead(String pgId) {
    var changed = false;
    final updated = inbox.value.map((item) {
      if (item.pgId == pgId && !item.isRead) {
        changed = true;
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList();
    if (changed) {
      inbox.value = updated;
    }
  }

  void markDailyQuoteAsRead() {
    var changed = false;
    final updated = inbox.value.map((item) {
      if (item.pgId == null && !item.isRead) {
        changed = true;
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList();
    if (changed) {
      inbox.value = updated;
    }
  }

  void markAllAsRead() {
    if (inbox.value.every((item) => item.isRead)) return;
    inbox.value = inbox.value
        .map((item) => item.copyWith(isRead: true))
        .toList();
  }

  void _addInboxItem({
    required String title,
    required String body,
    String? pgId,
  }) {
    final current = List<AppNotificationItem>.from(inbox.value);
    current.insert(
      0,
      AppNotificationItem(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        pgId: pgId,
        timestamp: DateTime.now(),
      ),
    );
    inbox.value = current.take(30).toList();
  }
}
