import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/work_task_type.dart';
import '../../state/app_scope.dart';
import 'widgets/empty_state.dart';
import 'widgets/plant_card.dart';

/// "Mis Plantas" tab body: plant list or empty state.
class PlantsTab extends StatelessWidget {
  const PlantsTab({
    super.key,
    required this.plants,
    required this.onOpenDetail,
    required this.onFilterByPlant,
    required this.onAddPlant,
  });

  final List<Plant> plants;
  final ValueChanged<Plant> onOpenDetail;
  final ValueChanged<Plant> onFilterByPlant;
  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    if (plants.isEmpty) {
      return EmptyStateView(
        emoji: '🪴',
        title: 'Tu jardín está vacío',
        description:
            'Agrega tus plantas para llevar un control estricto de sus riegos, abonos y podas.',
        buttonLabel: 'Añadir Planta',
        buttonIcon: Icons.add,
        onPressed: onAddPlant,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: plants.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final plant = plants[index];
        return PlantCard(
          plant: plant,
          onOpenDetail: () => onOpenDetail(plant),
          onDelete: () => _confirmDelete(context, plant),
          onFilter: () => onFilterByPlant(plant),
          onQuickAction: (type) => _quickLog(context, plant, type),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Plant plant) async {
    final vm = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('¿Eliminar planta?'),
        content: Text(
            '¿Estás seguro de que deseas eliminar la planta "${plant.name}"? Esta acción no se puede deshacer.'),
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
      await vm.deletePlant(plant.id);
    }
  }

  Future<void> _quickLog(
      BuildContext context, Plant plant, WorkTaskType type) async {
    final vm = AppScope.of(context);
    await vm.addWorkLog(
      plantId: plant.id,
      plantName: plant.name,
      taskType: type.labelWithEmoji,
      notes: 'Registro rápido desde la ficha de planta',
      rating: 5,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('¡Registrado: ${type.label} para ${plant.name}! 💚')),
      );
    }
  }
}
