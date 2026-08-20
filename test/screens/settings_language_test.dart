import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
import 'package:bonsaidroid_vibe/screens/dialogs/telemetry_consent_dialog.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';
import 'package:bonsaidroid_vibe/theme/app_theme.dart';

/// Opens the language [DropdownButtonFormField] (which shows only the
/// currently-selected option's label until tapped) and picks [label] from
/// its popped-up menu.
Future<void> _pickLanguage(WidgetTester tester, String label) async {
  await tester.tap(find.byType(DropdownButtonFormField<LanguageModeSetting>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pump();
  await tester.pumpAndSettle();
}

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

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  testWidgets('switching to English in Settings actually re-renders the UI in English',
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

      // Starts in Spanish.
      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('IDIOMA'), findsOneWidget); // settingsSectionLanguage, uppercased
      // Closed dropdown shows the current (default) selection — DropdownButton
      // renders it twice (a visible copy plus an offstage sizing copy).
      expect(find.text('Sistema'), findsWidgets); // langOptionSystem

      await _pickLanguage(tester, 'English');

      // The view model's preference flipped...
      expect(viewModel.languageMode, LanguageModeSetting.en);
      // ...and the whole tree actually re-rendered in English, not just the
      // preference silently changing underneath unchanged Spanish copy
      // (this was the exact bug before the language switcher was wired up
      // for real).
      expect(find.text('LANGUAGE'), findsOneWidget); // settingsSectionLanguage
      // Closed dropdown now reflects the newly-picked language.
      expect(find.text('English'), findsWidgets);

      // The dropdown's menu still offers the other languages, e.g. Spanish.
      await tester.tap(find.byType(DropdownButtonFormField<LanguageModeSetting>));
      await tester.pumpAndSettle();
      expect(find.text('Español'), findsOneWidget);
      await tester.tapAt(const Offset(1, 1)); // dismiss the open menu
      await tester.pumpAndSettle();

      // Bottom nav re-labeled too — switch tabs to confirm.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Inicio'), findsNothing);
    });
  });
}
