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

Future<void> _waitForLoad(WidgetTester tester) async {
  var attempts = 0;
  while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty &&
      attempts < 20) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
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
      await _dismissTelemetryPrompt(tester);

      // Open the add-plant dialog from the Plantas tab.
      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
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

  testWidgets('the unfiltered species list is sorted alphabetically',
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
      await _dismissTelemetryPrompt(tester);

      await tester.tap(find.widgetWithText(BottomNavItem, 'Plantas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.list));
      await tester.pumpAndSettle();

      // Each result row is a common-name Text followed by a scientific-name
      // Text, in that order — so every even index is a common name. Only
      // the items within the dialog's fixed viewport get built, but that's
      // still enough to catch a non-alphabetical (declaration) order,
      // including the accented "Árbol de Jade" entry that a naive
      // case-insensitive compareTo would misplace after every 'z' name.
      final texts = tester
          .widgetList<Text>(find.descendant(
              of: find.byKey(const Key('speciesPickerList')),
              matching: find.byType(Text)))
          .map((t) => t.data!)
          .toList();
      final commonNames = [for (var i = 0; i < texts.length; i += 2) texts[i]];
      expect(commonNames, isNotEmpty);

      final folded = commonNames.map(_foldDiacritics).toList();
      final sorted = [...folded]..sort();
      expect(folded, sorted);
    });
  });
}

const _diacriticsFold = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ñ': 'n', 'ç': 'c', 'ý': 'y', 'ÿ': 'y',
};

String _foldDiacritics(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_diacriticsFold[ch] ?? ch);
  }
  return buffer.toString();
}
