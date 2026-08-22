import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/data/models.dart';

void main() {
  group('Plant', () {
    test('toJson/fromJson round-trip preserves all fields', () {
      final plant = Plant(
        id: 7,
        name: 'Ficus',
        type: 'arce_palmatum',
        location: 'Terraza',
        emoji: '🌳',
        addedDate: 1000,
        acquiredDate: 2000,
        profileImageUri: '/path/to/photo.jpg',
        notes: 'Some notes',
        style: 'Chokkan',
        price: 49.99,
        purchaseLocation: 'Vivero El Bonsái',
        remindersEnabled: false,
      );

      final restored = Plant.fromJson(plant.toJson());

      expect(restored.id, plant.id);
      expect(restored.name, plant.name);
      expect(restored.type, plant.type);
      expect(restored.location, plant.location);
      expect(restored.emoji, plant.emoji);
      expect(restored.addedDate, plant.addedDate);
      expect(restored.acquiredDate, plant.acquiredDate);
      expect(restored.profileImageUri, plant.profileImageUri);
      expect(restored.notes, plant.notes);
      expect(restored.style, plant.style);
      expect(restored.price, plant.price);
      expect(restored.purchaseLocation, plant.purchaseLocation);
      expect(restored.remindersEnabled, plant.remindersEnabled);
    });

    test('toJson omits profileImageUri and price when null, fromJson leaves them null', () {
      final plant = Plant(name: 'Bare', addedDate: 1000, acquiredDate: 1000);

      final json = plant.toJson();
      expect(json.containsKey('profileImageUri'), isFalse);
      expect(json.containsKey('price'), isFalse);

      final restored = Plant.fromJson(json);
      expect(restored.profileImageUri, isNull);
      expect(restored.price, isNull);
    });

    test('fromJson tolerates missing optional fields with sane defaults', () {
      final restored = Plant.fromJson({'name': 'Minimal'});

      expect(restored.name, 'Minimal');
      expect(restored.type, '');
      expect(restored.location, '');
      expect(restored.emoji, '🪴');
      expect(restored.notes, '');
      expect(restored.profileImageUri, isNull);
      expect(restored.style, '');
      expect(restored.price, isNull);
      expect(restored.purchaseLocation, '');
      expect(restored.remindersEnabled, isTrue);
    });

    test('copyWith falls back to the old value for every field when omitted', () {
      final original = Plant(
        id: 1,
        name: 'Original',
        type: 'olivo',
        location: 'Interior',
        emoji: '🌵',
        addedDate: 500,
        acquiredDate: 600,
        profileImageUri: '/old.jpg',
        notes: 'old notes',
        style: 'Moyogi',
        price: 12.5,
        purchaseLocation: 'Old Nursery',
        remindersEnabled: false,
      );

      final copy = original.copyWith(name: 'Renamed');

      expect(copy.name, 'Renamed');
      expect(copy.type, original.type);
      expect(copy.location, original.location);
      expect(copy.emoji, original.emoji);
      expect(copy.addedDate, original.addedDate);
      expect(copy.acquiredDate, original.acquiredDate);
      expect(copy.profileImageUri, original.profileImageUri);
      expect(copy.notes, original.notes);
      expect(copy.style, original.style);
      expect(copy.price, original.price);
      expect(copy.purchaseLocation, original.purchaseLocation);
      expect(copy.remindersEnabled, original.remindersEnabled);
    });

    test('copyWith cannot clear profileImageUri with an explicit null (uses ??)', () {
      // Documents the exact semantics AppViewModel.updatePlantProfilePhoto's
      // doc comment relies on: passing profileImageUri: null to copyWith is
      // indistinguishable from omitting it, so clearing a profile photo must
      // go through a direct Plant(...) construction instead.
      final original = Plant(
        name: 'HasPhoto',
        addedDate: 1,
        acquiredDate: 1,
        profileImageUri: '/existing.jpg',
      );

      final copy = original.copyWith(profileImageUri: null);

      expect(copy.profileImageUri, '/existing.jpg');
    });
  });

  group('PlantWorkLog', () {
    test('toJson/fromJson round-trip preserves all fields', () {
      final log = PlantWorkLog(
        id: 3,
        plantId: 42,
        plantName: 'Ficus',
        taskType: 'Riego 💧',
        workDate: 12345,
        notes: 'Watered well',
        rating: 4,
      );

      final restored = PlantWorkLog.fromJson(log.toJson());

      expect(restored.id, log.id);
      expect(restored.plantId, log.plantId);
      expect(restored.plantName, log.plantName);
      expect(restored.taskType, log.taskType);
      expect(restored.workDate, log.workDate);
      expect(restored.notes, log.notes);
      expect(restored.rating, log.rating);
    });

    test('fromJson defaults rating to 5 and notes to empty when missing', () {
      final restored = PlantWorkLog.fromJson({
        'plantId': 1,
        'plantName': 'X',
        'taskType': 'WATERING',
      });

      expect(restored.rating, 5);
      expect(restored.notes, '');
    });

    test('copyWith falls back to the old value for every field when omitted', () {
      final original = PlantWorkLog(
        plantId: 1,
        plantName: 'X',
        taskType: 'PRUNING',
        workDate: 999,
        notes: 'note',
        rating: 3,
      );

      final copy = original.copyWith(rating: 5);

      expect(copy.rating, 5);
      expect(copy.plantId, original.plantId);
      expect(copy.plantName, original.plantName);
      expect(copy.taskType, original.taskType);
      expect(copy.workDate, original.workDate);
      expect(copy.notes, original.notes);
    });
  });

  group('PlantPhoto', () {
    test('toJson/fromJson round-trip preserves all fields', () {
      final photo = PlantPhoto(
        id: 9,
        plantId: 5,
        imageUri: '/img.jpg',
        notes: 'Evolution shot',
        addedDate: 8888,
      );

      final restored = PlantPhoto.fromJson(photo.toJson());

      expect(restored.id, photo.id);
      expect(restored.plantId, photo.plantId);
      expect(restored.imageUri, photo.imageUri);
      expect(restored.notes, photo.notes);
      expect(restored.addedDate, photo.addedDate);
    });

    test('fromJson tolerates a missing imageUri/notes with empty-string defaults', () {
      final restored = PlantPhoto.fromJson({'plantId': 1});

      expect(restored.imageUri, '');
      expect(restored.notes, '');
    });

    test('copyWith falls back to the old value for every field when omitted', () {
      final original = PlantPhoto(
        plantId: 1,
        imageUri: '/a.jpg',
        notes: 'n',
        addedDate: 100,
      );

      final copy = original.copyWith(notes: 'updated');

      expect(copy.notes, 'updated');
      expect(copy.plantId, original.plantId);
      expect(copy.imageUri, original.imageUri);
      expect(copy.addedDate, original.addedDate);
    });
  });
}
