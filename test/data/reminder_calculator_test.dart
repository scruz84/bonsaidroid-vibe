import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/data/models.dart';
import 'package:bonsaidroid_vibe/data/reminder_calculator.dart';
import 'package:bonsaidroid_vibe/data/work_task_type.dart';

// 'arce_palmatum' (Acer palmatum) is a plain `_deciduous`-built species with
// no per-species overrides, so its calendar is exactly:
//   WATERING: all year          PRUNING: Jan, Feb, Nov, Dec
//   FERTILIZING: Mar–Jun, Sep–Nov   PINCHING: Apr–Jul
//   WIRING: Oct–Feb              DEFOLIATION: Jun, Jul
//   REPOTTING: Feb, Mar          SPRAYING: Mar, Apr, Nov, Dec
//   CLEANING: all year           WOODWORK: Nov, Dec, Jan, Feb
// (see lib/data/species_registry.dart's `_deciduous` builder).
const _catalogSpecies = 'arce_palmatum';

Plant _plant({int id = 1, String type = _catalogSpecies}) =>
    Plant(id: id, name: 'Test Bonsai', type: type, acquiredDate: 0);

PlantWorkLog _log({
  int plantId = 1,
  required WorkTaskType taskType,
  required DateTime workDate,
}) {
  return PlantWorkLog(
    plantId: plantId,
    plantName: 'Test Bonsai',
    taskType: taskType.key,
    workDate: workDate.millisecondsSinceEpoch,
  );
}

void main() {
  group('ReminderCalculator.dueTaskTypes', () {
    test('returns the species-recommended tasks for the given month', () {
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(),
        plantWorkLogs: const [],
        onDate: DateTime(2026, 1, 15), // January
      );
      expect(
        due,
        {
          WorkTaskType.watering,
          WorkTaskType.pruning,
          WorkTaskType.wiring,
          WorkTaskType.cleaning,
          WorkTaskType.woodwork,
        },
      );
    });

    test('returns an empty set for a plant with no catalog match', () {
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(type: 'not_a_real_species'),
        plantWorkLogs: const [],
        onDate: DateTime(2026, 1, 15),
      );
      expect(due, isEmpty);
    });

    test('returns an empty set for a plant with no species set at all', () {
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(type: ''),
        plantWorkLogs: const [],
        onDate: DateTime(2026, 1, 15),
      );
      expect(due, isEmpty);
    });

    test('suppresses a task already logged this calendar month', () {
      final logs = [
        _log(taskType: WorkTaskType.watering, workDate: DateTime(2026, 1, 10)),
      ];
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(),
        plantWorkLogs: logs,
        onDate: DateTime(2026, 1, 15),
      );
      expect(due.contains(WorkTaskType.watering), isFalse);
      // Unrelated recommended tasks for the month stay due.
      expect(due.contains(WorkTaskType.pruning), isTrue);
    });

    test('a log in a different month does not suppress the current month', () {
      final logs = [
        _log(taskType: WorkTaskType.watering, workDate: DateTime(2025, 12, 20)),
      ];
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(),
        plantWorkLogs: logs,
        onDate: DateTime(2026, 1, 15),
      );
      expect(due.contains(WorkTaskType.watering), isTrue);
    });

    test('a log for a different plant does not suppress this plant\'s task', () {
      final logs = [
        _log(plantId: 99, taskType: WorkTaskType.watering, workDate: DateTime(2026, 1, 10)),
      ];
      final due = ReminderCalculator.dueTaskTypes(
        plant: _plant(id: 1),
        plantWorkLogs: logs,
        onDate: DateTime(2026, 1, 15),
      );
      expect(due.contains(WorkTaskType.watering), isTrue);
    });
  });

  group('ReminderCalculator.upcomingOccurrences', () {
    test('schedules one occurrence per due task type, on the earliest due day', () {
      final occurrences = ReminderCalculator.upcomingOccurrences(
        plants: [_plant()],
        workLogs: const [],
        from: DateTime(2026, 1, 1),
      );
      // The default 14-day window from Jan 1 never leaves January, so every
      // task due in January is due on day 0 itself.
      expect(occurrences.length, 5);
      expect(occurrences.every((o) => o.date == DateTime(2026, 1, 1)), isTrue);
      expect(
        occurrences.map((o) => o.taskType).toSet(),
        {
          WorkTaskType.watering,
          WorkTaskType.pruning,
          WorkTaskType.wiring,
          WorkTaskType.cleaning,
          WorkTaskType.woodwork,
        },
      );
    });

    test('picks up a task that only becomes due after the window rolls into next month', () {
      final occurrences = ReminderCalculator.upcomingOccurrences(
        plants: [_plant()],
        workLogs: const [],
        from: DateTime(2026, 1, 30), // window: Jan 30 – Feb 12
      );
      final byTaskType = {for (final o in occurrences) o.taskType: o.date};

      // Already due in January, so scheduled on day 0 of the window.
      for (final alreadyDue in [
        WorkTaskType.watering,
        WorkTaskType.pruning,
        WorkTaskType.wiring,
        WorkTaskType.cleaning,
        WorkTaskType.woodwork,
      ]) {
        expect(byTaskType[alreadyDue], DateTime(2026, 1, 30),
            reason: '$alreadyDue should already be due in January');
      }
      // REPOTTING (Feb, Mar) isn't due until the window crosses into
      // February — the first such day is Feb 1.
      expect(byTaskType[WorkTaskType.repotting], DateTime(2026, 2, 1));
      // Never due in this window at all.
      expect(byTaskType.containsKey(WorkTaskType.fertilizing), isFalse);
      expect(byTaskType.containsKey(WorkTaskType.pinching), isFalse);
    });

    test('skips plants with no catalog species match', () {
      final occurrences = ReminderCalculator.upcomingOccurrences(
        plants: [_plant(type: 'not_a_real_species')],
        workLogs: const [],
        from: DateTime(2026, 1, 1),
      );
      expect(occurrences, isEmpty);
    });

    test('skips a plant that has opted out via remindersEnabled', () {
      final plant = Plant(
        id: 1,
        name: 'Opted-out Bonsai',
        type: _catalogSpecies,
        acquiredDate: 0,
        remindersEnabled: false,
      );
      final occurrences = ReminderCalculator.upcomingOccurrences(
        plants: [plant],
        workLogs: const [],
        from: DateTime(2026, 1, 1),
      );
      expect(occurrences, isEmpty);
    });

    test('remindersEnabled=false does not affect dueTaskTypes itself', () {
      // The per-plant opt-out is a scheduling-layer concern
      // (upcomingOccurrences), not a care-calendar one — dueTaskTypes still
      // reports what's recommended regardless of the flag.
      final plant = Plant(
        id: 1,
        name: 'Opted-out Bonsai',
        type: _catalogSpecies,
        acquiredDate: 0,
        remindersEnabled: false,
      );
      final due = ReminderCalculator.dueTaskTypes(
        plant: plant,
        plantWorkLogs: const [],
        onDate: DateTime(2026, 1, 15),
      );
      expect(due, isNotEmpty);
    });
  });
}
