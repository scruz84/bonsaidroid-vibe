import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/models.dart';
import '../data/reminder_calculator.dart';
import '../data/work_task_type.dart';
import '../l10n/app_localizations.dart';

const _androidChannelId = 'care_reminders';
const _androidChannelName = 'Care reminders';
const _androidChannelDescription =
    'Local reminders for watering, pruning, and other seasonal bonsai care tasks.';

/// Local hour-of-day (device-local time) reminders are scheduled for.
const _reminderHourOfDay = 9;

/// The only place in the app that talks to `flutter_local_notifications` —
/// entirely on-device scheduling, no account/server involved, matching the
/// no-network decision in ROADMAP.md. Notifications stay off until the user
/// opts in via Settings (see `AppViewModel.remindersEnabled`); nothing here
/// runs automatically at first launch.
///
/// Every plugin call is wrapped so a missing platform channel (unit tests,
/// an unsupported desktop target, `initialize()` never having run) fails
/// safe rather than crashing the app — reminders just silently don't fire.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Set (from the notification-tap callback, or a cold start launched by
  /// tapping one) to the plant id a reminder pointed at. `main.dart` listens
  /// for this and pushes `PlantDetailScreen` for it — kept as a plain
  /// notifier rather than this service importing a screen widget directly,
  /// so `services/` doesn't depend on `screens/`.
  final ValueNotifier<int?> pendingPlantId = ValueNotifier<int?>(null);

  /// Sets up the plugin and local timezone database. Safe to call once at
  /// startup unconditionally — it does not request notification permission
  /// or schedule anything by itself.
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      try {
        final localTimezone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
      } catch (error) {
        // Falls back to the `timezone` package's UTC default — reminders
        // may land at the wrong wall-clock hour, but still fire.
        debugPrint('ReminderService: local timezone lookup failed: $error');
      }
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      // Permission is requested explicitly and only when the user opts in
      // (see `requestPermission`) — never implicitly at init time.
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidInit, iOS: darwinInit),
        onDidReceiveNotificationResponse: _onNotificationTap,
      );
      _initialized = true;
    } catch (error, stack) {
      _initialized = false;
      debugPrint('ReminderService: init failed, reminders stay off: $error\n$stack');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    final plantId = int.tryParse(response.payload ?? '');
    if (plantId != null) pendingPlantId.value = plantId;
  }

  /// Checks whether the app was cold-started by the user tapping a
  /// reminder, and if so queues the same deep link a foreground tap would.
  /// Call once, after the widget tree exists (`main.dart`'s first frame).
  Future<void> handleAppLaunchDetails() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return;
      final plantId = int.tryParse(details!.notificationResponse?.payload ?? '');
      if (plantId != null) pendingPlantId.value = plantId;
    } catch (error) {
      debugPrint('ReminderService: reading launch details failed: $error');
    }
  }

  /// Requests the OS notification permission. Only ever called from
  /// `AppViewModel.setRemindersEnabled(true)`, i.e. only when the user
  /// explicitly turns the Settings toggle on. Treats a missing platform
  /// channel (tests, unsupported desktop targets) as "granted" rather than
  /// blocking the preference — there's no real notification to suppress on
  /// those targets anyway. A real, explicit user denial on Android/iOS
  /// still comes back as `false`.
  Future<bool> requestPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
      }
      return true;
    } catch (error) {
      debugPrint('ReminderService: permission request failed, treating as granted: $error');
      return true;
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (error) {
      debugPrint('ReminderService: cancelAll failed: $error');
    }
  }

  /// Recomputes and re-schedules every upcoming care reminder from scratch.
  /// Called whenever plants/work logs change and reminders are enabled (see
  /// `AppViewModel._rescheduleReminders`) — cancels everything previously
  /// scheduled first, since a plant edit/deletion or a freshly-logged task
  /// can invalidate any of it.
  Future<void> rescheduleAll({
    required List<Plant> plants,
    required List<PlantWorkLog> workLogs,
    Locale? preferredLocale,
  }) async {
    try {
      await _plugin.cancelAll();
      final locale = _resolveLocale(preferredLocale);
      final l10n = await AppLocalizations.delegate.load(locale);
      final occurrences = ReminderCalculator.upcomingOccurrences(
        plants: plants,
        workLogs: workLogs,
        from: DateTime.now(),
      );
      var notificationId = 0;
      for (final occurrence in occurrences) {
        final scheduledDate = tz.TZDateTime(
          tz.local,
          occurrence.date.year,
          occurrence.date.month,
          occurrence.date.day,
          _reminderHourOfDay,
        );
        await _plugin.zonedSchedule(
          id: notificationId++,
          title: '${_taskLabel(l10n, occurrence.taskType)} · ${occurrence.plantName}',
          body: l10n.reminderNotificationBody,
          scheduledDate: scheduledDate,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _androidChannelId,
              _androidChannelName,
              channelDescription: _androidChannelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          payload: '${occurrence.plantId}',
        );
      }
    } catch (error, stack) {
      debugPrint('ReminderService: rescheduleAll failed: $error\n$stack');
    }
  }

  Locale _resolveLocale(Locale? preferred) {
    final supported = AppLocalizations.supportedLocales;
    final candidate = preferred ?? WidgetsBinding.instance.platformDispatcher.locale;
    for (final locale in supported) {
      if (locale.languageCode == candidate.languageCode) return locale;
    }
    return supported.first;
  }

  String _taskLabel(AppLocalizations l10n, WorkTaskType type) {
    final label = switch (type) {
      WorkTaskType.watering => l10n.taskTypeWatering,
      WorkTaskType.fertilizing => l10n.taskTypeFertilizing,
      WorkTaskType.pruning => l10n.taskTypePruning,
      WorkTaskType.pinching => l10n.taskTypePinching,
      WorkTaskType.wiring => l10n.taskTypeWiring,
      WorkTaskType.defoliation => l10n.taskTypeDefoliation,
      WorkTaskType.repotting => l10n.taskTypeRepotting,
      WorkTaskType.cleaning => l10n.taskTypeCleaning,
      WorkTaskType.woodwork => l10n.taskTypeWoodwork,
      WorkTaskType.spraying => l10n.taskTypeSpraying,
      WorkTaskType.other => l10n.taskTypeOther,
    };
    return '${type.emoji} $label';
  }
}
