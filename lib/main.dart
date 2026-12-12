import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'screens/home/home_shell.dart';
import 'state/app_scope.dart';
import 'state/app_view_model.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // AppViewModel's constructor calls SharedPreferences.getInstance(), which
  // needs the platform-channel binding — must exist before it's constructed.
  WidgetsFlutterBinding.ensureInitialized();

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
