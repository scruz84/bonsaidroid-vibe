import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'screens/home/home_shell.dart';
import 'screens/plant_detail/plant_detail_screen.dart';
import 'services/reminder_service.dart';
import 'state/app_scope.dart';
import 'state/app_view_model.dart';
import 'theme/app_theme.dart';

/// App-wide navigator, so a care-reminder notification tap can open a
/// plant's detail screen from outside the widget tree (see
/// `ReminderService.pendingPlantId` and `_BonsaiDroidAppState`) — the app
/// has no navigation library/route stack otherwise.
final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  // AppViewModel's constructor calls SharedPreferences.getInstance(), which
  // needs the platform-channel binding — must exist before it's constructed.
  WidgetsFlutterBinding.ensureInitialized();

  // Sets up the notifications plugin only — never requests permission or
  // schedules anything by itself; that only happens once the user opts in
  // via the Settings reminders toggle. See AppViewModel.setRemindersEnabled.
  await ReminderService.instance.initialize();

  runApp(BonsaiDroidApp(viewModel: AppViewModel()));
}

class BonsaiDroidApp extends StatefulWidget {
  const BonsaiDroidApp({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<BonsaiDroidApp> createState() => _BonsaiDroidAppState();
}

class _BonsaiDroidAppState extends State<BonsaiDroidApp> {
  @override
  void initState() {
    super.initState();
    ReminderService.instance.pendingPlantId.addListener(_handlePendingPlantId);
    // Covers a cold start caused by tapping a reminder while the app was
    // killed — needs the widget tree (for navigatorKey) to exist first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ReminderService.instance.handleAppLaunchDetails();
    });
  }

  @override
  void dispose() {
    ReminderService.instance.pendingPlantId.removeListener(_handlePendingPlantId);
    super.dispose();
  }

  void _handlePendingPlantId() {
    final plantId = ReminderService.instance.pendingPlantId.value;
    if (plantId == null) return;
    ReminderService.instance.pendingPlantId.value = null;
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => PlantDetailScreen(plantId: plantId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      viewModel: widget.viewModel,
      child: Builder(
        builder: (context) {
          final vm = AppScope.of(context);
          final themeMode = switch (vm.themeMode) {
            ThemeModeSetting.light => ThemeMode.light,
            ThemeModeSetting.dark => ThemeMode.dark,
            ThemeModeSetting.system => ThemeMode.system,
          };
          return MaterialApp(
            navigatorKey: navigatorKey,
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
