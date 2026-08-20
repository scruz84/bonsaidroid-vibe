import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/work_task_type.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../state/app_view_model.dart';
import '../../theme/app_theme.dart';
import '../dialogs/edit_log_dialog.dart';
import 'header_section.dart';
import 'home_stats_card.dart';
import 'widgets/custom_chip.dart';
import 'widgets/empty_state.dart';
import 'widgets/work_log_card.dart';

/// "Bitácora" tab body: header, summary card, search field, task-type filter
/// chips, active plant-filter pill, and the filtered work-log list (or empty
/// state) — all in a single scroll view, so the header/summary scroll away
/// with the list instead of staying pinned above it.
class LogbookTab extends StatelessWidget {
  const LogbookTab({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.plantsCount,
    required this.worksThisWeekCount,
    required this.wateringWarningsCount,
    required this.hasPlants,
    required this.onAddLog,
    required this.onAddPlant,
  });

  final String headerTitle;
  final String headerSubtitle;
  final int plantsCount;
  final int worksThisWeekCount;
  final int wateringWarningsCount;
  final bool hasPlants;
  final VoidCallback onAddLog;
  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final logs = vm.filteredWorkLogs;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              HeaderSection(title: headerTitle, subtitle: headerSubtitle),
              HomeStatsCard(
                plantsCount: plantsCount,
                worksThisWeekCount: worksThisWeekCount,
                wateringWarningsCount: wateringWarningsCount,
              ),
              _buildFilters(context, vm, l10n),
            ],
          ),
        ),
        if (logs.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateView(
              emoji: '📝',
              title: l10n.emptyLogsTitle,
              description: hasPlants
                  ? l10n.emptyLogsDescHasPlants
                  : l10n.emptyLogsDescNoPlants,
              buttonLabel:
                  hasPlants ? l10n.btnRegisterFirstJob : l10n.btnAddFirstPlant,
              buttonIcon: hasPlants ? Icons.assignment : Icons.add,
              onPressed: hasPlants ? onAddLog : onAddPlant,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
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

  Widget _buildFilters(BuildContext context, AppViewModel vm, AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: vm.setSearchQuery,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.searchPlaceholder,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(l10n.titleFilterJobs.toUpperCase(),
                style: const TextStyle(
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
                label: l10n.filterAll,
                selected: vm.filterTaskType == null,
                onTap: () => vm.setFilterTaskType(null),
              ),
              const SizedBox(width: 8),
              for (final type in WorkTaskType.values) ...[
                CustomChip(
                  label: type.localizedLabel(context),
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
                label: l10n.filterByPlant(_plantNameFor(vm, vm.filterPlantId!)),
                onClear: () => vm.setFilterPlantId(null),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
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
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: Text(l10n.dialogDeleteLogTitle),
        content: Text(l10n.dialogDeleteLogMessage(log.plantName)),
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
      await vm.deleteWorkLog(log.id);
    }
  }
}

class _PlantFilterPill extends StatelessWidget {
  const _PlantFilterPill({required this.label, required this.onClear});

  /// Already-formatted "Filtering by: X" text (see [AppLocalizations
  /// .filterByPlant]).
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
          Text(label, style: const TextStyle(fontSize: 12)),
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
