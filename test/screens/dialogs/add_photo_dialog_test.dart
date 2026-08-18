import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/screens/dialogs/add_photo_dialog.dart';

void main() {
  group('resolvePhotoDate', () {
    test('falls back to ~now for a non-existent file path', () async {
      final before = DateTime.now().millisecondsSinceEpoch;
      final result = await resolvePhotoDate('/no/such/file/at/all.jpg');
      final after = DateTime.now().millisecondsSinceEpoch;

      // No real image (and no EXIF data) to read, so it should silently
      // fall back to "now" rather than throwing — same as native's
      // catch-and-ignore behavior in getPhotoInternalDate.
      expect(result, greaterThanOrEqualTo(before));
      expect(result, lessThanOrEqualTo(after));
    });

    test('falls back to ~now for a bundled Flutter asset path (not a real file)', () async {
      final before = DateTime.now().millisecondsSinceEpoch;
      final result = await resolvePhotoDate('assets/some_illustration.png');
      final after = DateTime.now().millisecondsSinceEpoch;

      expect(result, greaterThanOrEqualTo(before));
      expect(result, lessThanOrEqualTo(after));
    });
  });
}
