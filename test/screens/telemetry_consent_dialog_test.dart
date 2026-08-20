import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/data/plant_database.dart';
import 'package:bonsaidroid_vibe/l10n/app_localizations.dart';
import 'package:bonsaidroid_vibe/screens/dialogs/telemetry_consent_dialog.dart';
import 'package:bonsaidroid_vibe/state/app_scope.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';

Future<void> _waitForLoad(AppViewModel vm) async {
  var attempts = 0;
  while (vm.isLoading && attempts < 50) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    attempts++;
  }
}

Future<AppViewModel> _pumpDialog(WidgetTester tester) async {
  final vm = AppViewModel();
  await _waitForLoad(vm);
  await tester.pumpWidget(AppScope(
    viewModel: vm,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: TelemetryConsentDialog()),
    ),
  ));
  await tester.pumpAndSettle();
  return vm;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.close();
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  tearDownAll(() async {
    await AppDatabase.close();
  });

  testWidgets('toggle defaults on; confirming enables telemetry and marks the prompt seen',
      (tester) async {
    await tester.runAsync(() async {
      final vm = await _pumpDialog(tester);
      expect(vm.hasSeenTelemetryPrompt, isFalse);

      final switchWidget = tester.widget<Switch>(find.byType(Switch));
      expect(switchWidget.value, isTrue);

      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(vm.hasSeenTelemetryPrompt, isTrue);
      expect(vm.isTelemetryEnabled, isTrue);
    });
  });

  testWidgets('flipping the toggle off before confirming keeps telemetry off',
      (tester) async {
    await tester.runAsync(() async {
      final vm = await _pumpDialog(tester);

      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(vm.hasSeenTelemetryPrompt, isTrue);
      expect(vm.isTelemetryEnabled, isFalse);
    });
  });
}
