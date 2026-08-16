import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/data/work_task_type.dart';

void main() {
  group('WorkTaskType uniqueness', () {
    test('every type has a distinct key', () {
      final keys = WorkTaskType.values.map((t) => t.key).toSet();
      expect(keys.length, WorkTaskType.values.length);
    });

    test('every type has a distinct emoji', () {
      final emojis = WorkTaskType.values.map((t) => t.emoji).toSet();
      expect(emojis.length, WorkTaskType.values.length);
    });

    test('every type has a distinct color', () {
      final colors = WorkTaskType.values.map((t) => t.color.toARGB32()).toSet();
      expect(colors.length, WorkTaskType.values.length);
    });

    test('there are 11 task types', () {
      expect(WorkTaskType.values.length, 11);
    });
  });

  group('WorkTaskType.fromString multilingual tolerance', () {
    const cases = <String, WorkTaskType>{
      // Spanish (native display text, with and without emoji)
      'Riego': WorkTaskType.watering,
      'Riego 💧': WorkTaskType.watering,
      'Abonado': WorkTaskType.fertilizing,
      'Poda': WorkTaskType.pruning,
      'Pinzado': WorkTaskType.pinching,
      'Alambrado': WorkTaskType.wiring,
      'Defoliado': WorkTaskType.defoliation,
      'Transplante': WorkTaskType.repotting,
      'Limpieza': WorkTaskType.cleaning,
      'Trabajo en madera': WorkTaskType.woodwork,
      'Fumigado': WorkTaskType.spraying,
      // English
      'Watering': WorkTaskType.watering,
      'Fertilizing': WorkTaskType.fertilizing,
      'Pruning': WorkTaskType.pruning,
      'Pinching': WorkTaskType.pinching,
      'Wiring': WorkTaskType.wiring,
      'Defoliation': WorkTaskType.defoliation,
      'Repotting': WorkTaskType.repotting,
      'Cleaning': WorkTaskType.cleaning,
      'Deadwood work': WorkTaskType.woodwork,
      'Spraying & Fumigation': WorkTaskType.spraying,
      // French
      'Arrosage': WorkTaskType.watering,
      'Engrais': WorkTaskType.fertilizing,
      'Taille': WorkTaskType.pruning,
      'Pincement': WorkTaskType.pinching,
      'Ligature': WorkTaskType.wiring,
      'Nettoyage': WorkTaskType.cleaning,
      'Travail du bois': WorkTaskType.woodwork,
      'Traitement & Pulvérisation': WorkTaskType.spraying,
      // Italian
      'Annaffiatura': WorkTaskType.watering,
      'Concimazione': WorkTaskType.fertilizing,
      'Potatura': WorkTaskType.pruning,
      'Pinzatura': WorkTaskType.pinching,
      'Rinvaso': WorkTaskType.repotting,
      'Pulizia': WorkTaskType.cleaning,
      'Lavoro sul legno': WorkTaskType.woodwork,
      'Trattamento & Fumigazione': WorkTaskType.spraying,
      // Regression coverage for gaps this test suite originally found in
      // fromString's multilingual matching (fixed alongside these tests):
      // French "Défoliation" (the accented É broke the plain-ASCII
      // `DEFOL` substring match), Italian "Defogliazione" (doesn't contain
      // "DEFOL" at all), Italian "Legatura" for wiring (didn't contain any
      // of wiring's WIR/ALAMB/LIGA checks), and French "Rempotage" for
      // repotting (contains "POTA", which the pruning branch checked
      // first — now repotting is checked before pruning).
      'Défoliation': WorkTaskType.defoliation,
      'Defogliazione': WorkTaskType.defoliation,
      'Legatura': WorkTaskType.wiring,
      'Rempotage': WorkTaskType.repotting,
    };

    for (final entry in cases.entries) {
      test('"${entry.key}" resolves to ${entry.value}', () {
        expect(WorkTaskType.fromString(entry.key), entry.value);
      });
    }

    test('unrecognized text falls back to other', () {
      expect(WorkTaskType.fromString('Something Unrelated'), WorkTaskType.other);
      expect(WorkTaskType.fromString(''), WorkTaskType.other);
    });

    test('matching is case-insensitive', () {
      expect(WorkTaskType.fromString('riego'), WorkTaskType.watering);
      expect(WorkTaskType.fromString('RIEGO'), WorkTaskType.watering);
    });
  });
}
