import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
import 'package:bonsaidroid_vibe/screens/home/widgets/bottom_nav_item.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';
import 'package:bonsaidroid_vibe/theme/app_theme.dart';

Future<void> _waitForLoad(WidgetTester tester) async {
  var attempts = 0;
  while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty &&
      attempts < 20) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
    attempts++;
  }
}

/// Real sqlite writes complete in real wall-clock time, which `pumpAndSettle`
/// alone doesn't wait for (no animation is scheduled during the await), so
/// poll with real delays until [finder] stops matching.
Future<void> _waitUntilGone(WidgetTester tester, Finder finder) async {
  var attempts = 0;
  while (finder.evaluate().isNotEmpty && attempts < 20) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
    attempts++;
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // sqflite_common_ffi persists to a fixed path under .dart_tool/, not a
    // fresh temp dir per run, so start every run from a clean slate.
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  testWidgets(
      'Logbook empty state, Plants empty state, and full add-plant flow',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      // Pin the test locale to Spanish: this test asserts the app's default
      // (native-parity) copy, and the test harness otherwise defaults to
      // en_US, which is itself a supported locale so it resolves for real
      // rather than falling back.
      tester.platformDispatcher.localeTestValue = const Locale('es');
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final viewModel = AppViewModel();
      await tester.pumpWidget(BonsaiDroidApp(viewModel: viewModel));
      await tester.pump();
      await _waitForLoad(tester);

      // Starts on the Bitácora (logbook) tab, no plants yet.
      expect(find.text('No hay trabajos registrados'), findsOneWidget);
      expect(find.text('Añadir Mi Primera Planta'), findsOneWidget);

      // Switch to the Plantas tab.
      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();
      expect(find.text('Tu jardín está vacío'), findsOneWidget);

      // Open the add-plant dialog via the FAB.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Añadir Nueva Planta'), findsOneWidget);

      // Fill in the name and save.
      await tester.enterText(find.byType(TextField).first, 'Ficus Test');
      await tester.pump();
      await tester.ensureVisible(find.text('Guardar Planta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar Planta'));
      await tester.pump();
      await _waitUntilGone(tester, find.text('Añadir Nueva Planta'));
      await tester.pumpAndSettle();

      // Dialog closed, plant now shows in the list.
      expect(find.text('Añadir Nueva Planta'), findsNothing);
      expect(find.text('Ficus Test'), findsOneWidget);

      // Switch back to Bitácora and register a work log via the FAB.
      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();
      expect(find.text('Añadir Mi Primera Planta'), findsNothing);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Registrar Trabajo'), findsOneWidget);

      // The dialog's content is taller than the test surface, so scroll its
      // footer into view before tapping (a real user would scroll too).
      await tester.ensureVisible(find.text('Registrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar'));
      await tester.pump();
      await _waitUntilGone(tester, find.text('Registrar Trabajo'));
      await tester.pumpAndSettle();

      // Dialog closed, the default-task log now shows in the logbook.
      expect(find.text('Registrar Trabajo'), findsNothing);
      expect(find.text('Ficus Test'), findsOneWidget);
      // "Riego" legitimately appears twice: the always-visible filter chip
      // plus the new log's task-type tag.
      expect(find.text('Riego'), findsWidgets);

      // Open the plant's detail screen from the Plantas tab.
      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver detalles'));
      await tester.pumpAndSettle();
      // The screen kicks off a real sqlite fetch for the plant's photos as
      // soon as it mounts, but the spinner that depends on it only exists
      // inside the (not-yet-built) Cronología/Fotos tabs, so there's nothing
      // for _waitForLoad to poll yet — give the fetch real wall-clock time
      // directly instead.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('Resumen'), findsOneWidget);
      expect(find.text('Cronología'), findsOneWidget);
      expect(find.text('Fotos'), findsOneWidget);
      // Hero card shows the plant name (in addition to the app bar title).
      expect(find.text('Ficus Test'), findsWidgets);

      // Cronología tab shows the log created earlier.
      await tester.tap(find.text('Cronología'));
      await tester.pumpAndSettle();
      expect(find.text('Riego'), findsWidgets);

      // Fotos tab is empty (no photos added in this test).
      await tester.tap(find.text('Fotos'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No hay fotos de evolución'), findsOneWidget);

      // Back out to the plant list.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Mis Plantas'), findsOneWidget);

      // Ajustes tab: switching theme actually persists on the view model.
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);

      // Settings is a lazy ListView; scroll "Oscuro" into the built tree
      // before interacting with it.
      await tester.scrollUntilVisible(find.text('Oscuro'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oscuro'));
      await tester.pump();
      expect(viewModel.themeMode, ThemeModeSetting.dark);

      // Clear-all-data: confirm dialog, then verify plants/logs are gone.
      await tester.scrollUntilVisible(find.text('Borrar Toda la Base de Datos'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Borrar Toda la Base de Datos'));
      await tester.pumpAndSettle();
      expect(find.text('¿Borrar todos los datos?'), findsOneWidget);

      await tester.tap(find.text('Borrar todo'));
      await tester.pump();
      await _waitUntilGone(tester, find.text('¿Borrar todos los datos?'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();
      expect(find.text('Tu jardín está vacío'), findsOneWidget);
    });
  });

  testWidgets(
      'Bottom bar and FAB stay above the system navigation bar (edge-to-edge)',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      // Simulate Android's 3-button navigation bar drawn over the app's
      // window in edge-to-edge mode (48 logical px at the default DPR).
      const navBarHeight = 48.0;
      final dpr = tester.view.devicePixelRatio;
      tester.view.padding = FakeViewPadding(bottom: navBarHeight * dpr);
      tester.view.viewPadding = FakeViewPadding(bottom: navBarHeight * dpr);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      final viewModel = AppViewModel();
      await tester.pumpWidget(BonsaiDroidApp(viewModel: viewModel));
      await tester.pump();
      await _waitForLoad(tester);

      final screenHeight = tester.view.physicalSize.height / dpr;
      final safeBottom = screenHeight - navBarHeight;

      for (final item in find.byType(BottomNavItem).evaluate()) {
        final rect = tester.getRect(find.byWidget(item.widget));
        expect(rect.bottom, lessThanOrEqualTo(safeBottom));
      }
      expect(
        tester.getRect(find.byType(FloatingActionButton)).bottom,
        lessThanOrEqualTo(safeBottom),
      );
    });
  });
}
