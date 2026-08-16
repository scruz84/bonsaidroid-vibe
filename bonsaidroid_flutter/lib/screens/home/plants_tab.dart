import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/work_task_type.dart';
import '../../l10n/app_localizations.dart';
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
      final l10n = AppLocalizations.of(context)!;
      return EmptyStateView(
        emoji: '🪴',
        title: l10n.emptyPlantsTitle,
        description: l10n.emptyPlantsDesc,
        buttonLabel: l10n.btnAddPlant,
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
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: Text(l10n.dialogDeletePlantTitle),
        content: Text(l10n.dialogDeletePlantMessage(plant.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.btnDelete, style: const TextStyle(color: Colors.red)),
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
    final l10n = AppLocalizations.of(context)!;
    await vm.addWorkLog(
      plantId: plant.id,
      plantName: plant.name,
      taskType: type.localizedLabelWithEmoji(context),
      notes: l10n.quickLogFromPlantSheetNotes,
      rating: 5,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(l10n.toastQuickActionSuccess(
                type.localizedLabel(context), plant.name))),
      );
    }
  }
}
