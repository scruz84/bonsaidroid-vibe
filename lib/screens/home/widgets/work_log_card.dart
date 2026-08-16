import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models.dart';
import '../../../data/work_task_type.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';

/// Row item in the Logbook tab list — task icon badge, plant name + date
/// pill, task-type tag + star rating, notes, edit/delete actions.
class WorkLogCard extends StatelessWidget {
  const WorkLogCard({
    super.key,
    required this.log,
    this.onEdit,
    required this.onDelete,
  });

  final PlantWorkLog log;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final taskType = WorkTaskType.fromString(log.taskType);
    final date = DateTime.fromMillisecondsSinceEpoch(log.workDate);
    final dateLabel = _formatRelativeDate(context, date);

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kCardRadius),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: taskType.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(taskType.icon, color: taskType.color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          log.plantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(kPillRadius),
                        ),
                        child: Text(
                          dateLabel,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: taskType.color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          taskType.localizedLabel(context),
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: taskType.color),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: List.generate(5, (index) {
                          final filled = index < log.rating;
                          return Icon(
                            filled ? Icons.star : Icons.star_border,
                            size: 11,
                            color: filled
                                ? scheme.primary
                                : scheme.onSurfaceVariant.withValues(alpha: 0.2),
                          );
                        }),
                      ),
                    ],
                  ),
                  if (log.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      log.notes,
                      style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface.withValues(alpha: 0.8)),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: kPolishPrimary),
                    onPressed: onEdit,
                    tooltip: l10n.btnEdit,
                  ),
                IconButton(
                  icon: Icon(Icons.delete,
                      size: 18,
                      color: scheme.error.withValues(alpha: 0.7)),
                  onPressed: onDelete,
                  tooltip: l10n.btnDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatRelativeDate(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    final l10n = AppLocalizations.of(context)!;
    if (diff == 0) return l10n.dateToday;
    if (diff == 1) return l10n.dateYesterday;
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
