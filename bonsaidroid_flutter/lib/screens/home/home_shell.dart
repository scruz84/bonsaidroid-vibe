import 'package:flutter/material.dart';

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

  static const _titles = ['Bitácora', 'Mis Plantas', 'Ajustes'];
  static const _subtitles = [
    'Resumen de trabajos realizados',
    'Colección de plantas de tu jardín',
    'Gestión y copia de seguridad de tus datos',
  ];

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
          const SnackBar(
              content:
                  Text('Añade una planta primero antes de registrar un trabajo')),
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.help_outline, color: kPolishPrimary),
        title: const Text('¿Qué significa este porcentaje?'),
        content: const Text(
          'Este porcentaje calcula la proporción de tareas de mantenimiento y '
          'cuidados registradas con una valoración excelente de salud (4 o 5 '
          'estrellas) sobre el total de trabajos recientes en tu bitácora.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);

    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final weekAgo = now - const Duration(days: 7).inMilliseconds;
    final weeklyLogs = vm.workLogs.where((l) => l.workDate >= weekAgo).toList();
    final tasksCount = weeklyLogs.isNotEmpty ? weeklyLogs.length : vm.workLogs.length;
    final tasksText = '$tasksCount trabajos';
    int percentage;
    if (weeklyLogs.isNotEmpty) {
      final good = weeklyLogs.where((l) => l.rating >= 4).length;
      percentage = ((good * 100) / weeklyLogs.length).round();
    } else if (vm.workLogs.isNotEmpty) {
      final good = vm.workLogs.where((l) => l.rating >= 4).length;
      percentage = ((good * 100) / vm.workLogs.length).round();
    } else {
      percentage = 82;
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HeaderSection(
                title: _titles[_tabIndex], subtitle: _subtitles[_tabIndex]),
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
            label: 'Inicio',
            selected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
          BottomNavItem(
            icon: Icons.yard,
            label: 'Plantas',
            selected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
          BottomNavItem(
            icon: Icons.settings,
            label: 'Ajustes',
            selected: _tabIndex == 2,
            onTap: () => setState(() => _tabIndex = 2),
          ),
        ],
      ),
    );
  }
}
