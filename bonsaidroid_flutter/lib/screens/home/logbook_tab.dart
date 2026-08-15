import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/work_task_type.dart';
import '../../state/app_scope.dart';
import '../../state/app_view_model.dart';
import '../../theme/app_theme.dart';
import '../dialogs/edit_log_dialog.dart';
import 'widgets/custom_chip.dart';
import 'widgets/empty_state.dart';
import 'widgets/work_log_card.dart';

/// "Bitácora" tab body: search field, task-type filter chips, active
/// plant-filter pill, and the filtered work-log list (or empty state).
class LogbookTab extends StatelessWidget {
  const LogbookTab({
    super.key,
    required this.hasPlants,
    required this.onAddLog,
    required this.onAddPlant,
  });

  final bool hasPlants;
  final VoidCallback onAddLog;
  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final logs = vm.filteredWorkLogs;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: vm.setSearchQuery,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Buscar por planta o notas...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: vm.searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => vm.setSearchQuery(''),
                    ),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kCardRadius)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('FILTRAR TRABAJOS',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: kSoftGray,
                    letterSpacing: 1)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              CustomChip(
                label: 'Todos',
                selected: vm.filterTaskType == null,
                onTap: () => vm.setFilterTaskType(null),
              ),
              const SizedBox(width: 8),
              for (final type in WorkTaskType.values) ...[
                CustomChip(
                  label: type.label,
                  icon: type.icon,
                  selected: vm.filterTaskType == type,
                  onTap: () => vm.setFilterTaskType(type),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (vm.filterPlantId != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _PlantFilterPill(
                label: _plantNameFor(vm, vm.filterPlantId!),
                onClear: () => vm.setFilterPlantId(null),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Expanded(
          child: logs.isEmpty
              ? EmptyStateView(
                  emoji: '📝',
                  title: 'No hay trabajos registrados',
                  description: hasPlants
                      ? 'Registra tu primer riego, abonado o poda para llevar la bitácora de tus plantas al día.'
                      : 'Primero debes registrar alguna planta para empezar a anotar trabajos sobre ella.',
                  buttonLabel: hasPlants
                      ? 'Registrar Primer Trabajo'
                      : 'Añadir Mi Primera Planta',
                  buttonIcon: hasPlants ? Icons.assignment : Icons.add,
                  onPressed: hasPlants ? onAddLog : onAddPlant,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return WorkLogCard(
                      log: log,
                      onEdit: () => showDialog(
                        context: context,
                        builder: (_) => EditLogDialog(log: log),
                      ),
                      onDelete: () => _confirmDelete(context, log),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _plantNameFor(AppViewModel vm, int plantId) {
    for (final plant in vm.plants) {
      if (plant.id == plantId) return plant.name;
    }
    return '';
  }

  Future<void> _confirmDelete(BuildContext context, PlantWorkLog log) async {
    final vm = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('¿Eliminar trabajo?'),
        content: Text(
            '¿Estás seguro de que deseas eliminar este registro de trabajo de ${log.plantName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.deleteWorkLog(log.id);
    }
  }
}

class _PlantFilterPill extends StatelessWidget {
  const _PlantFilterPill({required this.label, required this.onClear});

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(kFieldRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Filtrando por: $label', style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          InkWell(
            onTap: onClear,
            child: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }
}
