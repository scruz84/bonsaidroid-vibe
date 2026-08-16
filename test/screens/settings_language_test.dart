import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/main.dart';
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

      // Starts in Spanish.
      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('IDIOMA'), findsOneWidget); // settingsSectionLanguage, uppercased

      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.pumpAndSettle();

      // The view model's preference flipped...
      expect(viewModel.languageMode, LanguageModeSetting.en);
      // ...and the whole tree actually re-rendered in English, not just the
      // preference silently changing underneath unchanged Spanish copy
      // (this was the exact bug before the language switcher was wired up
      // for real).
      expect(find.text('LANGUAGE'), findsOneWidget); // settingsSectionLanguage
      expect(find.text('Español'), findsOneWidget); // still an option, unselected

      // Bottom nav re-labeled too — switch tabs to confirm.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Inicio'), findsNothing);
    });
  });
}
