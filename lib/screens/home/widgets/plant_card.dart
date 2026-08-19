import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models.dart';
import '../../../data/species_registry.dart';
import '../../../data/work_task_type.dart';
import '../../../l10n/app_localizations.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/stored_image.dart';
import 'quick_action_button.dart';

/// Last-watering summary for one plant's card: the most recent "Riego" date
/// (if any), and whether it's overdue relative to that plant's own average
/// watering interval (needs at least 2 past waterings to have an average to
/// compare against — a single or zero logs never trigger the warning).
class _WateringStatus {
  const _WateringStatus({this.lastWateringDate, this.isOverdue = false});

  final int? lastWateringDate;
  final bool isOverdue;

  factory _WateringStatus.from(List<PlantWorkLog> plantLogs) {
    final waterings = plantLogs
        .where((l) => WorkTaskType.fromString(l.taskType) == WorkTaskType.watering)
        .toList()
      ..sort((a, b) => a.workDate.compareTo(b.workDate));
    if (waterings.isEmpty) return const _WateringStatus();
    final last = waterings.last.workDate;
    if (waterings.length < 2) return _WateringStatus(lastWateringDate: last);

    var totalInterval = 0;
    for (var i = 1; i < waterings.length; i++) {
      totalInterval += waterings[i].workDate - waterings[i - 1].workDate;
    }
    final avgIntervalMs = totalInterval / (waterings.length - 1);
    final sinceLastMs = DateTime.now().millisecondsSinceEpoch - last;
    return _WateringStatus(lastWateringDate: last, isOverdue: sinceLastMs > avgIntervalMs);
  }
}

/// Row item in the Plants tab list — avatar, name/species/location/date,
/// delete/filter actions, notes, and 3 quick-log buttons + "Ver detalles".
class PlantCard extends StatelessWidget {
  const PlantCard({
    super.key,
    required this.plant,
    required this.onOpenDetail,
    required this.onDelete,
    required this.onFilter,
    required this.onQuickAction,
  });

  final Plant plant;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;
  final VoidCallback onFilter;
  final ValueChanged<WorkTaskType> onQuickAction;

  static const _quickActions = [
    WorkTaskType.watering,
    WorkTaskType.fertilizing,
    WorkTaskType.pruning,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final plantLogs = AppScope.of(context).workLogs.where((l) => l.plantId == plant.id).toList();
    final watering = _WateringStatus.from(plantLogs);
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kCardRadius),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Avatar(plant: plant),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plant.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plant.type.isEmpty
                              ? l10n.plantNoType
                              : SpeciesRegistry.displayName(plant.type, context),
                          style: const TextStyle(fontSize: 13, color: kSoftGray),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.place,
                                size: 13, color: kPolishPrimary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                plant.location.isEmpty
                                    ? l10n.plantNoLocation
                                    : plant.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12, color: kSoftGray),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 12, color: kPolishPrimary),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      l10n.plantAcquiredDateFormat(DateFormat('dd/MM/yyyy')
                                          .format(DateTime.fromMillisecondsSinceEpoch(
                                              plant.acquiredDate))),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 12, color: kSoftGray),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.water_drop,
                                      size: 12,
                                      color: watering.isOverdue
                                          ? scheme.error
                                          : kPolishPrimary),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      watering.lastWateringDate == null
                                          ? l10n.plantNoWateringLogged
                                          : l10n.plantLastWateringFormat(DateFormat('dd/MM/yyyy')
                                              .format(DateTime.fromMillisecondsSinceEpoch(
                                                  watering.lastWateringDate!))),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: watering.isOverdue
                                              ? scheme.error
                                              : kSoftGray,
                                          fontWeight: watering.isOverdue
                                              ? FontWeight.w600
                                              : FontWeight.normal),
                                    ),
                                  ),
                                  if (watering.isOverdue) ...[
                                    const SizedBox(width: 3),
                                    Tooltip(
                                      message: l10n.accessibilityWateringOverdue,
                                      child: Icon(Icons.warning_amber_rounded,
                                          size: 14, color: scheme.error),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        icon: Icon(Icons.delete,
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withValues(alpha: 0.7)),
                        onPressed: onDelete,
                        tooltip: l10n.accessibilityDeletePlant,
                      ),
                      IconButton(
                        icon: const Icon(Icons.filter_list,
                            color: kPolishPrimary),
                        onPressed: onFilter,
                        tooltip: l10n.accessibilityViewHistory,
                      ),
                    ],
                  ),
                ],
              ),
              if (plant.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(kFieldRadius),
                  ),
                  child: Text(plant.notes, style: const TextStyle(fontSize: 13)),
                ),
              ],
              const SizedBox(height: 12),
              Divider(color: scheme.outline.withValues(alpha: 0.15), height: 1),
              const SizedBox(height: 12),
              Text(
                l10n.titleQuickRegister.toUpperCase(),
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: kSoftGray,
                    letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      for (final type in _quickActions) ...[
                        QuickActionButton(
                          icon: type.icon,
                          color: scheme.primary,
                          tooltip: type.localizedLabel(context),
                          onTap: () => onQuickAction(type),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kPolishPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onOpenDetail,
                    icon: const Icon(Icons.info_outline, size: 14),
                    label: Text(l10n.viewDetails),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final uri = plant.profileImageUri;
    if (uri != null && uri.isNotEmpty) {
      return Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kPolishPrimary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: StoredImage(uri: uri),
      );
    }
    return _fallback(scheme);
  }

  Widget _fallback(ColorScheme scheme) {
    return Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(plant.emoji, style: const TextStyle(fontSize: 26)),
    );
  }
}
