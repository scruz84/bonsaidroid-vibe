import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
import 'package:bonsaidroid_vibe/screens/dialogs/telemetry_consent_dialog.dart';
import 'package:bonsaidroid_vibe/screens/home/widgets/bottom_nav_item.dart';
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

  testWidgets(
      'deleting a plant from its own detail screen does not crash the '
      'navigator (regression: an explicit Navigator.pop() after '
      'deletePlant() raced with the screen\'s own "plant no longer found" '
      'auto-pop, double-popping the route)', (tester) async {
    await tester.runAsync(() async {
      tester.platformDispatcher.localeTestValue = const Locale('es');
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final viewModel = AppViewModel();
      await _waitForLoad(viewModel);
      await viewModel.addPlant(name: 'Ficus', acquiredDate: 1000);
      expect(viewModel.plants, hasLength(1));

      await tester.pumpWidget(BonsaiDroidApp(viewModel: viewModel));
      await tester.pumpAndSettle();
      await _dismissTelemetryPrompt(tester);

      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver detalles'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Eliminar planta'));
      await tester.pumpAndSettle();
      expect(find.text('¿Eliminar planta?'), findsOneWidget);

      await tester.tap(find.text('Eliminar'));

      // deletePlant() is a real (runAsync) async DB round-trip that doesn't
      // itself schedule a frame until it resolves, so pumpAndSettle() alone
      // can return before it's done — poll instead.
      var attempts = 0;
      while (viewModel.plants.isNotEmpty && attempts < 50) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
        attempts++;
      }
      await tester.pumpAndSettle();

      // The bug: this used to throw from a double Navigator.pop() when
      // deleting from within the plant's own detail screen.
      expect(tester.takeException(), isNull);
      expect(viewModel.plants, isEmpty);
      // Back on the plants list, not stuck on/crashed inside the detail
      // screen.
      expect(find.text('Ver detalles'), findsNothing);
    });
  });
}
