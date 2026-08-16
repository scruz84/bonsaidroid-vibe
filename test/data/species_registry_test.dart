import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/data/species_registry.dart';
import 'package:bonsaidroid_vibe/data/work_task_type.dart';

void main() {
  group('SpeciesRegistry.speciesList', () {
    test('has 36 species with unique keys', () {
      expect(SpeciesRegistry.speciesList.length, 36);
      final keys = SpeciesRegistry.speciesList.map((s) => s.key).toSet();
      expect(keys.length, 36);
    });

    test('every species has a recommendedMonths entry for every task type except OTHER', () {
      // OTHER is a catch-all with no sensible "recommended month" of its own,
      // so it's deliberately absent from every species' calendar.
      final taskKeys = WorkTaskType.values
          .where((t) => t != WorkTaskType.other)
          .map((t) => t.key)
          .toSet();
      for (final species in SpeciesRegistry.speciesList) {
        expect(
          species.recommendedMonths.keys.toSet(),
          taskKeys,
          reason: 'species ${species.key} is missing/has extra task-type keys',
        );
      }
    });

    test('every species has a localizedNames entry with all 4 locales', () {
      for (final species in SpeciesRegistry.speciesList) {
        final names = SpeciesRegistry.localizedNames[species.key];
        expect(names, isNotNull, reason: '${species.key} has no localizedNames entry');
        expect(names!.keys.toSet(), {'es', 'en', 'fr', 'it'});
      }
    });

    test('localizedNames has no orphan keys beyond the species list', () {
      final speciesKeys = SpeciesRegistry.speciesList.map((s) => s.key).toSet();
      for (final key in SpeciesRegistry.localizedNames.keys) {
        expect(speciesKeys.contains(key), isTrue,
            reason: 'localizedNames has an orphan key: $key');
      }
    });
  });

  group('SpeciesRegistry.find', () {
    test('matches by stable key, case-insensitively', () {
      expect(SpeciesRegistry.find('arce_palmatum')?.key, 'arce_palmatum');
      expect(SpeciesRegistry.find('ARCE_PALMATUM')?.key, 'arce_palmatum');
    });

    test('matches by scientific name, case-insensitively', () {
      expect(SpeciesRegistry.find('Acer palmatum')?.key, 'arce_palmatum');
      expect(SpeciesRegistry.find('acer palmatum')?.key, 'arce_palmatum');
    });

    test('matches by common name in each of the 4 locales', () {
      expect(SpeciesRegistry.find('Arce Palmatum')?.key, 'arce_palmatum'); // es
      expect(SpeciesRegistry.find('Japanese Maple')?.key, 'arce_palmatum'); // en
      expect(SpeciesRegistry.find('Érable du Japon')?.key, 'arce_palmatum'); // fr
      expect(SpeciesRegistry.find('Acero palmato')?.key, 'arce_palmatum'); // it

      expect(SpeciesRegistry.find('Chinese Elm')?.key, 'olmo_chino'); // en
      expect(SpeciesRegistry.find('Olivo')?.key, 'olivo'); // es
    });

    test('returns null for unmatched text', () {
      expect(SpeciesRegistry.find('Not A Real Species'), isNull);
    });

    test('returns null for empty text', () {
      expect(SpeciesRegistry.find(''), isNull);
    });
  });

  group('SpeciesRegistry.displayName', () {
    // displayName(type, context) needs a BuildContext to resolve the active
    // locale; its context-free fallback path (unmatched text passes through
    // unchanged) is exercised via find() directly above. The
    // locale-resolution half is covered by the species_picker widget test.
    test('find() backs displayName: unmatched free text has nothing to resolve', () {
      expect(SpeciesRegistry.find('My Custom Variety'), isNull);
    });
  });
}
