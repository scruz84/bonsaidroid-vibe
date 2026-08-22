import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models.dart';
import '../../data/species_registry.dart';
import '../../data/work_task_type.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';
import '../dialogs/change_profile_photo_dialog.dart';
import 'widgets/photo_viewer_screen.dart';

// Native's recommended-tasks grid shows this fixed 8-task subset.
const _recommendedGridTasks = [
  WorkTaskType.watering,
  WorkTaskType.fertilizing,
  WorkTaskType.pruning,
  WorkTaskType.pinching,
  WorkTaskType.wiring,
  WorkTaskType.defoliation,
  WorkTaskType.repotting,
  WorkTaskType.spraying,
];

/// "Resumen" tab: hero card (profile photo, name, species, stats, notes),
/// a recommended-tasks-this-month chip grid driven by the species registry,
/// and a per-task-type "last work" list with a quick-log action.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.plant, required this.photos});

  final Plant plant;
  final List<PlantPhoto> photos;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final plantLogs = vm.workLogs.where((l) => l.plantId == plant.id).toList();
    final species = SpeciesRegistry.find(plant.type);
    final now = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroCard(plant: plant, species: species, photos: photos),
          const SizedBox(height: 16),
          _RecommendedTasksCard(species: species, month: now.month - 1),
          const SizedBox(height: 20),
          Text(
            l10n.lastWorkByType.toUpperCase(),
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: kSoftGray,
                letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          for (final type in WorkTaskType.values) ...[
            _LastWorkCard(
              type: type,
              log: _lastLogFor(plantLogs, type),
              onQuickLog: () => _quickLog(context, type),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  PlantWorkLog? _lastLogFor(List<PlantWorkLog> logs, WorkTaskType type) {
    PlantWorkLog? latest;
    for (final log in logs) {
      if (WorkTaskType.fromString(log.taskType) != type) continue;
      if (latest == null || log.workDate > latest.workDate) latest = log;
    }
    return latest;
  }

  Future<void> _quickLog(BuildContext context, WorkTaskType type) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    await vm.addWorkLog(
      plantId: plant.id,
      plantName: plant.name,
      taskType: type.localizedLabelWithEmoji(context),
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.plant, required this.species, required this.photos});

  final Plant plant;
  final BonsaiSpecies? species;
  final List<PlantPhoto> photos;

  Future<void> _openChangeProfilePhoto(BuildContext context) async {
    final vm = AppScope.of(context);
    final photos = await vm.getPhotosForPlant(plant.id);
    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (_) => ChangeProfilePhotoDialog(plant: plant, photos: photos),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kHeroRadius),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => openProfilePhotoViewer(context, plant, photos),
                  child: _Avatar(plant: plant, scheme: scheme),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _openChangeProfilePhoto(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPolishPrimary,
                        border: Border.all(color: scheme.surface, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              plant.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              plant.type.isEmpty
                  ? l10n.plantNoType
                  : (species?.localizedCommonName(context) ?? plant.type),
              style: const TextStyle(fontSize: 14, color: kSoftGray),
            ),
            if (species != null) ...[
              const SizedBox(height: 2),
              Text(
                species!.scientificName,
                style: const TextStyle(
                    fontSize: 12, fontStyle: FontStyle.italic, color: kSoftGray),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: scheme.outline.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.calendar_today,
                    label: l10n.plantAcquiredDateLabel,
                    value: DateFormat('dd/MM/yyyy')
                        .format(DateTime.fromMillisecondsSinceEpoch(plant.acquiredDate)),
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.place,
                    label: l10n.plantLocationLabel,
                    value: plant.location.isEmpty ? l10n.plantNoLocation : plant.location,
                  ),
                ),
              ],
            ),
            if (plant.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(kFieldRadius),
                ),
                child: Text(plant.notes, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.plant, required this.scheme});

  final Plant plant;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final uri = plant.profileImageUri;
    if (uri != null && uri.isNotEmpty) {
      return Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
            shape: BoxShape.circle, border: Border.all(color: kPolishPrimary, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: StoredImage(uri: uri),
      );
    }
    return Container(
      width: 110,
      height: 110,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primaryContainer),
      child: Text(plant.emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: kPolishPrimary),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: kSoftGray)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _RecommendedTasksCard extends StatelessWidget {
  const _RecommendedTasksCard({required this.species, required this.month});

  final BonsaiSpecies? species;
  final int month; // 0-11

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final monthName = DateFormat.MMMM(locale).format(DateTime(2024, month + 1));
    return Card(
      elevation: 0,
      color: scheme.primaryContainer.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kHeroRadius),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.date_range, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.recommendedTasksTitle(monthName),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (species != null) ...[
              Text(
                l10n.recommendedTasksDesc(
                    species!.localizedCommonName(context), species!.scientificName),
                style: const TextStyle(fontSize: 12, color: kSoftGray),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _recommendedGridTasks.length; i += 2) ...[
                Row(
                  children: [
                    Expanded(
                        child: _RecommendationChip(
                            type: _recommendedGridTasks[i],
                            species: species!,
                            month: month)),
                    const SizedBox(width: 8),
                    if (i + 1 < _recommendedGridTasks.length)
                      Expanded(
                          child: _RecommendationChip(
                              type: _recommendedGridTasks[i + 1],
                              species: species!,
                              month: month))
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ] else
              Text(
                l10n.recommendedTasksFallback,
                style: const TextStyle(fontSize: 13, color: kSoftGray),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationChip extends StatelessWidget {
  const _RecommendationChip(
      {required this.type, required this.species, required this.month});

  final WorkTaskType type;
  final BonsaiSpecies species;
  final int month;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recommended = species.recommendedMonths[type.key]?.contains(month) ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: recommended
            ? scheme.primary.withValues(alpha: 0.08)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(kFieldRadius),
        border: recommended ? Border.all(color: scheme.primary) : null,
      ),
      child: Row(
        children: [
          Text(recommended ? '✅' : '❌', style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              type.localizedLabel(context),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: recommended ? scheme.onSurface : kSoftGray),
            ),
          ),
        ],
      ),
    );
  }
}

class _LastWorkCard extends StatelessWidget {
  const _LastWorkCard({required this.type, required this.log, required this.onQuickLog});

  final WorkTaskType type;
  final PlantWorkLog? log;
  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final log = this.log;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kFieldRadius),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: type.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(type.icon, color: type.color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.localizedLabel(context),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  if (log != null) ...[
                    Row(
                      children: [
                        Text(
                          DateFormat('dd/MM/yyyy')
                              .format(DateTime.fromMillisecondsSinceEpoch(log.workDate)),
                          style: TextStyle(fontSize: 11, color: type.color),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < log.rating ? Icons.star : Icons.star_border,
                              size: 10,
                              color: i < log.rating
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (log.notes.isNotEmpty)
                      Text(
                        log.notes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: kSoftGray),
                      ),
                  ] else
                    Text(l10n.noWorkRecorded,
                        style: const TextStyle(fontSize: 12, color: kSoftGray)),
                ],
              ),
            ),
            Container(
              decoration:
                  BoxDecoration(color: type.color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: IconButton(
                icon: Icon(Icons.add, size: 18, color: type.color),
                onPressed: onQuickLog,
                tooltip: l10n.quickLogTooltip,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
