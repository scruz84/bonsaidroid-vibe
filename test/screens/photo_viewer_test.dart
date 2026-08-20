import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
import 'package:bonsaidroid_vibe/screens/dialogs/telemetry_consent_dialog.dart';
import 'package:bonsaidroid_vibe/screens/home/widgets/bottom_nav_item.dart';
import 'package:bonsaidroid_vibe/screens/plant_detail/widgets/photo_viewer_screen.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';

Future<void> _waitForLoad(AppViewModel vm) async {
  var attempts = 0;
  while (vm.isLoading && attempts < 50) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    attempts++;
  }
}

/// Dismisses the first-run telemetry consent prompt if it's showing (a
/// fresh AppViewModel always has `hasSeenTelemetryPrompt == false`, and the
/// dialog's modal barrier blocks interaction with everything behind it) —
/// no-op if it isn't there.
Future<void> _dismissTelemetryPrompt(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final dialog = find.byType(TelemetryConsentDialog);
  if (dialog.evaluate().isEmpty) return;
  await tester.tap(find.descendant(of: dialog, matching: find.byType(TextButton)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  testWidgets('tapping a photo thumbnail in the Fotos tab opens the full-screen viewer',
      (tester) async {
    await tester.runAsync(() async {
      tester.platformDispatcher.localeTestValue = const Locale('es');
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final viewModel = AppViewModel();
      await _waitForLoad(viewModel);
      await viewModel.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = viewModel.plants.single;
      await viewModel.addPlantPhoto(
          plantId: plant.id, imageUri: 'assets/some_illustration.png');

      await tester.pumpWidget(BonsaiDroidApp(viewModel: viewModel));
      await tester.pumpAndSettle();
      await _dismissTelemetryPrompt(tester);

      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver detalles'));
      await tester.pumpAndSettle();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();

      await tester.tap(find.text('Fotos'));
      await tester.pumpAndSettle();

      // Not open yet.
      expect(find.byType(PhotoViewerScreen), findsNothing);

      // Tap the thumbnail (not the edit/delete buttons overlaid on it).
      await tester.tap(find.byType(Hero).first);
      await tester.pumpAndSettle();

      expect(find.byType(PhotoViewerScreen), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(PageView), findsOneWidget);

      // Closing via the X button returns to the Fotos tab.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewerScreen), findsNothing);
      expect(find.text('Fotos'), findsWidgets);
    });
  });
}
