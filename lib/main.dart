import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'screens/home/home_shell.dart';
import 'services/telemetry_service.dart';
import 'state/app_scope.dart';
import 'state/app_view_model.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // AppViewModel's constructor calls SharedPreferences.getInstance(), which
  // needs the platform-channel binding — must exist before it's constructed.
  WidgetsFlutterBinding.ensureInitialized();

  // Telemetry collection must be set to match the user's already-recorded
  // choice as early as possible — Crashlytics uses the flag's value on each
  // launch to decide whether to send reports queued from a previous crash,
  // and it must default to OFF (never sent) until the first-run consent
  // prompt has actually been resolved, regardless of the underlying
  // preference's default. See AppViewModel.hasSeenTelemetryPrompt and
  // DEVELOPMENT_RULES.md.
  await TelemetryService.instance.initialize();
  final prefs = await SharedPreferences.getInstance();
  final telemetryAllowed = (prefs.getBool(keyHasSeenTelemetryPrompt) ?? false) &&
      (prefs.getBool(keyTelemetryEnabled) ?? true);
  await TelemetryService.instance.setCollectionEnabled(telemetryAllowed);
  TelemetryService.instance.attachErrorHandlers();

  runApp(BonsaiDroidApp(viewModel: AppViewModel()));
}

class BonsaiDroidApp extends StatelessWidget {
  const BonsaiDroidApp({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      viewModel: viewModel,
      child: Builder(
        builder: (context) {
          final vm = AppScope.of(context);
          final themeMode = switch (vm.themeMode) {
            ThemeModeSetting.light => ThemeMode.light,
            ThemeModeSetting.dark => ThemeMode.dark,
            ThemeModeSetting.system => ThemeMode.system,
          };
          return MaterialApp(
            title: 'BonsaiDroid',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(ThemeModeSetting.light, Brightness.light),
            darkTheme: buildAppTheme(ThemeModeSetting.dark, Brightness.dark),
            themeMode: themeMode,
            locale: vm.resolvedLocale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
