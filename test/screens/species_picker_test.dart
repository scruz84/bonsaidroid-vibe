import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';

Future<void> _waitForLoad(WidgetTester tester) async {
  var attempts = 0;
  while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty &&
      attempts < 20) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
    attempts++;
  }
}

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
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  testWidgets(
      'picking a predefined species fills the type field, and it survives a save + reopen',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      tester.platformDispatcher.localeTestValue = const Locale('es');
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final viewModel = AppViewModel();
      await tester.pumpWidget(BonsaiDroidApp(viewModel: viewModel));
      await tester.pump();
      await _waitForLoad(tester);

      // Open the add-plant dialog from the Plantas tab.
      await tester.tap(find.text('Plantas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Añadir Nueva Planta'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Species Test');
      await tester.pump();

      // Open the species picker via the type field's list-icon suffix.
      await tester.tap(find.byIcon(Icons.list));
      await tester.pumpAndSettle();
      expect(find.text('Seleccionar Especie de Bonsái'), findsOneWidget);

      // Narrow down via search (a partial query, so the search field's own
      // text doesn't collide with the exact result text below), then pick
      // the one result.
      await tester.enterText(find.byType(TextField).last, 'Arce Pal');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arce Palmatum'));
      await tester.pumpAndSettle();

      // Picker closed, type field now shows the picked species' name.
      expect(find.text('Seleccionar Especie de Bonsái'), findsNothing);
      expect(find.text('Arce Palmatum'), findsOneWidget);

      // Save the plant.
      await tester.ensureVisible(find.text('Guardar Planta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar Planta'));
      await tester.pump();
      await _waitUntilGone(tester, find.text('Añadir Nueva Planta'));
      await tester.pumpAndSettle();

      expect(find.text('Species Test'), findsOneWidget);
      expect(find.text('Arce Palmatum'), findsOneWidget); // on the plant card

      // Open the plant's detail screen, then its edit dialog.
      await tester.tap(find.text('Ver detalles'));
      await tester.pumpAndSettle();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      expect(find.text('Editar Planta'), findsOneWidget);

      // The stable-key storage fix means this still resolves to the
      // localized species name after a save+reopen round-trip, not raw
      // stored text or an empty field.
      expect(find.text('Arce Palmatum'), findsWidgets);
    });
  });
}
