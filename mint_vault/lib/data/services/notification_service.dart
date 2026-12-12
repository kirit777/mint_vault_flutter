import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../core/l10n/notification_translations.dart';
import '../../core/utils/formatters.dart';
import '../models/warranty_model.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'mintvault_warranty_alerts';
  static const String _channelName = 'Warranty Expiry Alerts';
  static const String _channelDesc =
      'Offline reminders 1 month, 1 week, and 1 day before warranty expiry.';

  static const List<int> trackedIntervals = [30, 7, 1];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _plugin.initialize(settings: initSettings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
        ),
      );

      _initialized = true;
    } catch (_) {
      // Keeps widget tests and unsupported desktop runners safe
    }
  }

  /// Requests Android 13+ notification + exact alarm permissions and iOS permissions.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await initialize();
    if (!_initialized) return false;

    bool granted = true;
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        final notifGranted =
            await androidImpl.requestNotificationsPermission();
        if (notifGranted != null) granted = notifGranted;
        try {
          await androidImpl.requestExactAlarmsPermission();
        } catch (_) {}
      }

      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        final iosGranted = await iosImpl.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (iosGranted != null) granted = iosGranted;
      }
    } catch (_) {
      return false;
    }
    return granted;
  }

  NotificationDetails _details({required bool urgent}) {
    final android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: urgent ? Importance.max : Importance.high,
      priority: urgent ? Priority.max : Priority.high,
      playSound: true,
      enableVibration: true,
      styleInformation: const BigTextStyleInformation(''),
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return NotificationDetails(android: android, iOS: ios);
  }

  /// Deterministic positive 32-bit ID unique to (warrantyId, daysBefore).
  int _idFor(String warrantyId, int daysBefore) {
    int hash = 2166136261;
    final key = '${warrantyId}_$daysBefore';
    for (int i = 0; i < key.length; i++) {
      hash ^= key.codeUnitAt(i);
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }
    return (hash % 2000000000) + 100;
  }

  /// Cancels all scheduled alerts for a specific warranty.
  Future<void> cancelWarrantyNotifications(String warrantyId) async {
    if (!_initialized || kIsWeb) return;
    for (final days in const [30, 14, 7, 1]) {
      try {
        await _plugin.cancel(id: _idFor(warrantyId, days));
      } catch (_) {}
    }
  }

  /// Schedules the 3 warranty expiry alerts (1 month, 1 week, 1 day before).
  Future<void> scheduleWarrantyNotifications({
    required WarrantyModel warranty,
    required String languageCode,
  }) async {
    if (kIsWeb) return;
    await initialize();
    if (!_initialized) return;

    await cancelWarrantyNotifications(warranty.id);

    final daysList = warranty.reminderDays.isEmpty
        ? trackedIntervals
        : warranty.reminderDays;

    final now = DateTime.now();
    final expiryStr = AppFormatters.shortDate(warranty.expiryDate);

    for (final daysBefore in daysList) {
      final targetDay = warranty.expiryDate.subtract(Duration(days: daysBefore));
      DateTime fireLocal = DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
        9,
        0,
      );

      // If the reminder date is today and 9:00 AM has already passed, fire in 1 minute
      final isToday = targetDay.year == now.year &&
          targetDay.month == now.month &&
          targetDay.day == now.day;
      if (isToday && fireLocal.isBefore(now)) {
        fireLocal = now.add(const Duration(minutes: 1));
      }

      // Skip dates strictly in the past
      if (fireLocal.isBefore(now)) continue;

      final copy = NotificationTranslations.forWarranty(
        languageCode: languageCode,
        daysBefore: daysBefore,
        productName: warranty.productName,
        expiryDateFormatted: expiryStr,
      );

      final scheduledUtc = tz.TZDateTime.from(fireLocal.toUtc(), tz.UTC);
      final notifDetails = _details(urgent: daysBefore <= 1);
      final id = _idFor(warranty.id, daysBefore);

      try {
        await _plugin.zonedSchedule(
          id: id,
          title: copy.title,
          body: copy.body,
          scheduledDate: scheduledUtc,
          notificationDetails: notifDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: warranty.id,
        );
      } catch (_) {
        // Fallback if user declined exact alarm permission on Android 12+
        try {
          await _plugin.zonedSchedule(
            id: id,
            title: copy.title,
            body: copy.body,
            scheduledDate: scheduledUtc,
            notificationDetails: notifDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: warranty.id,
          );
        } catch (_) {}
      }
    }
  }

  /// Syncs notifications for every warranty in the vault.
  Future<void> syncAllWarranties({
    required List<WarrantyModel> warranties,
    required bool enabled,
    required String languageCode,
  }) async {
    if (kIsWeb) return;
    await initialize();
    if (!_initialized) return;

    await cancelAll();
    if (!enabled) return;

    for (final warranty in warranties) {
      await scheduleWarrantyNotifications(
        warranty: warranty,
        languageCode: languageCode,
      );
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Sends an immediate local notification so the user can verify permissions.
  Future<void> sendTestNotification(String languageCode) async {
    if (kIsWeb) return;
    await requestPermissions();
    if (!_initialized) return;

    final copy = NotificationTranslations.testAlert(languageCode);
    try {
      await _plugin.show(
        id: 999001,
        title: copy.title,
        body: copy.body,
        notificationDetails: _details(urgent: false),
      );
    } catch (_) {}
  }
}