import 'models.dart';
import 'species_registry.dart';
import 'work_task_type.dart';

/// One concrete, dated reminder for a single plant/task — the unit
/// [ReminderService] turns into an actual scheduled local notification.
class ReminderOccurrence {
  const ReminderOccurrence({
    required this.plantId,
    required this.plantName,
    required this.taskType,
    required this.date,
  });

  final int plantId;
  final String plantName;
  final WorkTaskType taskType;

  /// Local calendar date (year/month/day) the reminder should fire on — the
  /// caller (`ReminderService`) attaches the actual time-of-day.
  final DateTime date;

  @override
  String toString() =>
      'ReminderOccurrence(plantId: $plantId, taskType: ${taskType.key}, date: $date)';
}

/// Pure, platform-independent logic for deciding which care reminders are
/// due — no plugin/notification calls here, so it's trivially unit-testable
/// (mirrors [WateringStatus]'s "no IO" shape). Entirely offline: "time of
/// year" comes from [SpeciesRegistry]'s hand-authored monthly calendars plus
/// the device's own clock, never a geolocation/weather lookup.
class ReminderCalculator {
  ReminderCalculator._();

  /// The [WorkTaskType]s a species' calendar recommends for [month]
  /// (0-indexed, i.e. `DateTime.month - 1`) that haven't already been logged
  /// for [plant] since the first day of that same calendar month — so a task
  /// already done this month doesn't also get nagged about.
  ///
  /// Returns an empty set for a plant whose `type` doesn't match a
  /// [SpeciesRegistry] entry (free-text/manual species): there's no
  /// calendar to work from yet. See ROADMAP.md's species-coverage item for
  /// the planned generic-category fallback that will close this gap.
  static Set<WorkTaskType> dueTaskTypes({
    required Plant plant,
    required List<PlantWorkLog> plantWorkLogs,
    required DateTime onDate,
  }) {
    final species = SpeciesRegistry.find(plant.type);
    if (species == null) return const {};

    final month = onDate.month - 1;
    final due = <WorkTaskType>{};
    for (final entry in species.recommendedMonths.entries) {
      if (!entry.value.contains(month)) continue;
      final taskType = _taskTypeForKey(entry.key);
      if (taskType == null) continue;
      final alreadyLoggedThisMonth = plantWorkLogs.any((log) {
        if (log.plantId != plant.id) return false;
        if (WorkTaskType.fromString(log.taskType) != taskType) return false;
        final logged = DateTime.fromMillisecondsSinceEpoch(log.workDate);
        return logged.year == onDate.year && logged.month == onDate.month;
      });
      if (!alreadyLoggedThisMonth) due.add(taskType);
    }
    return due;
  }

  static WorkTaskType? _taskTypeForKey(String key) {
    for (final type in WorkTaskType.values) {
      if (type.key == key) return type;
    }
    return null;
  }

  /// Builds concrete, dated reminder occurrences for every plant across the
  /// next [days] days starting at [from] (default: the next 14 days).
  ///
  /// `flutter_local_notifications` can't run Dart while the app is killed,
  /// so rather than computing "what's due" live, a rolling window of
  /// concrete future dates is scheduled up front and recomputed whenever
  /// [ReminderService] is asked to reschedule (app foreground, or a
  /// plant/work-log mutation).
  ///
  /// At most one occurrence per plant/task-type pair is produced per call —
  /// the *earliest* due day within the window — so a still-due task doesn't
  /// generate a repeat reminder every day of its recommended window.
  ///
  /// A plant with [Plant.remindersEnabled] set to `false` is skipped
  /// entirely — this is the notification-scheduling layer's concern, not
  /// [dueTaskTypes]'s: what a species calendar recommends doesn't change
  /// just because the user opted this one plant out of being nagged about it.
  static List<ReminderOccurrence> upcomingOccurrences({
    required List<Plant> plants,
    required List<PlantWorkLog> workLogs,
    required DateTime from,
    int days = 14,
  }) {
    final occurrences = <ReminderOccurrence>[];
    for (final plant in plants) {
      if (!plant.remindersEnabled) continue;
      if (SpeciesRegistry.find(plant.type) == null) continue;
      final plantWorkLogs = workLogs.where((l) => l.plantId == plant.id).toList();
      final scheduledTaskTypes = <WorkTaskType>{};
      for (var i = 0; i < days; i++) {
        final day = DateTime(from.year, from.month, from.day).add(Duration(days: i));
        final due = dueTaskTypes(plant: plant, plantWorkLogs: plantWorkLogs, onDate: day);
        for (final taskType in due) {
          if (!scheduledTaskTypes.add(taskType)) continue; // already scheduled earlier in the window
          occurrences.add(ReminderOccurrence(
            plantId: plant.id,
            plantName: plant.name,
            taskType: taskType,
            date: day,
          ));
        }
      }
    }
    return occurrences;
  }
}
