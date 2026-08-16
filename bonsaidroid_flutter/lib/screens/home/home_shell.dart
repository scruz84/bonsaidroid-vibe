import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../state/app_view_model.dart';
import '../../theme/app_theme.dart';
import '../dialogs/add_log_dialog.dart';
import '../dialogs/plant_form_dialog.dart';
import '../plant_detail/plant_detail_screen.dart';
import '../settings/settings_screen.dart';
import 'header_section.dart';
import 'logbook_tab.dart';
import 'plants_tab.dart';
import 'weekly_progress_card.dart';
import 'widgets/bottom_nav_item.dart';

/// The main app scaffold: owns which of the 3 tabs (Bitácora/Plantas/Ajustes)
/// is showing, the hand-rolled bottom nav bar, and the FAB — mirrors native
/// `PlantAppScreenContent`'s single-Composable state machine (no navigation
/// library, no route stack).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  Future<void> _openAddPlant() {
    return showDialog(context: context, builder: (_) => const PlantFormDialog());
  }

  Future<void> _handleFabTap() async {
    if (_tabIndex == 1) {
      await _openAddPlant();
      return;
    }
    if (_tabIndex == 0) {
      final vm = AppScope.of(context);
      if (vm.plants.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.toastNeedPlantFirst)),
        );
        await _openAddPlant();
      } else {
        await showDialog(
          context: context,
          builder: (_) => AddLogDialog(plants: vm.plants),
        );
      }
    }
  }

  void _showHelpDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.help_outline, color: kPolishPrimary),
        title: Text(l10n.helpProgressPercentageTitle),
        content: Text(l10n.helpProgressPercentageDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.btnUnderstood),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final titles = [l10n.titleLogbook, l10n.titlePlants, l10n.titleSettings];
    final subtitles = [l10n.subtitleLogbook, l10n.subtitlePlants, l10n.subtitleSettings];

    final now = DateTime.now().millisecondsSinceEpoch;
    final weekAgo = now - const Duration(days: 7).inMilliseconds;
    final weeklyLogs = vm.workLogs.where((l) => l.workDate >= weekAgo).toList();
    final tasksCount = weeklyLogs.isNotEmpty ? weeklyLogs.length : vm.workLogs.length;
    final tasksText = l10n.weeklyTasksCount(tasksCount);
    // Always computed over all-time logs (not just the weekly subset used for
    // tasksText above) — matches native's progressPercent and the help
    // dialog copy, which explicitly describes it as a total-logbook ratio.
    int percentage;
    if (vm.workLogs.isNotEmpty) {
      final good = vm.workLogs.where((l) => l.rating >= 4).length;
      percentage = (good * 100) ~/ vm.workLogs.length;
    } else {
      percentage = 82;
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HeaderSection(
                title: titles[_tabIndex], subtitle: subtitles[_tabIndex]),
            if (_tabIndex == 0)
              WeeklyProgressCard(
                tasksText: tasksText,
                percentage: percentage,
                onHelpTap: _showHelpDialog,
              ),
            Expanded(child: _buildBody(vm)),
          ],
        ),
      ),
      floatingActionButton: _tabIndex == 2
          ? null
          : FloatingActionButton(
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              onPressed: _handleFabTap,
              child: const Icon(Icons.add, size: 32),
            ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildBody(AppViewModel vm) {
    switch (_tabIndex) {
      case 0:
        return LogbookTab(
          hasPlants: vm.plants.isNotEmpty,
          onAddLog: _handleFabTap,
          onAddPlant: _openAddPlant,
        );
      case 1:
        return PlantsTab(
          plants: vm.plants,
          onOpenDetail: (plant) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PlantDetailScreen(plantId: plant.id)),
            );
          },
          onFilterByPlant: (plant) {
            AppScope.of(context).setFilterPlantId(plant.id);
            setState(() => _tabIndex = 0);
          },
          onAddPlant: _openAddPlant,
        );
      default:
        return const SettingsScreen();
    }
  }

  Widget _buildBottomBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: Border(top: BorderSide(color: scheme.outline.withValues(alpha: 0.2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          BottomNavItem(
            icon: Icons.assignment,
            label: l10n.tabHome,
            selected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
          BottomNavItem(
            icon: Icons.yard,
            label: l10n.tabPlants,
            selected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
          BottomNavItem(
            icon: Icons.settings,
            label: l10n.tabSettings,
            selected: _tabIndex == 2,
            onTap: () => setState(() => _tabIndex = 2),
          ),
        ],
      ),
    );
  }
}
