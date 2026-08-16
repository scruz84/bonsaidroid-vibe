import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/stored_image.dart';

/// Renders an evolution photo as a chronology-feed entry, visually matched
/// to `WorkLogCard` so it blends into the same interleaved timeline.
class ChronologyPhotoCard extends StatelessWidget {
  const ChronologyPhotoCard({
    super.key,
    required this.photo,
    required this.onEdit,
    required this.onDelete,
  });

  final PlantPhoto photo;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final date = DateTime.fromMillisecondsSinceEpoch(photo.addedDate);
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
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                  width: 44, height: 44, child: StoredImage(uri: photo.imageUri)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.titleBonsaiPhotos,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: StoredImage(uri: photo.imageUri),
                    ),
                  ),
                  if (photo.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(photo.notes, style: const TextStyle(fontSize: 13)),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: kPolishPrimary),
                  onPressed: onEdit,
                  tooltip: l10n.btnEdit,
                ),
                IconButton(
                  icon: Icon(Icons.delete,
                      size: 18, color: scheme.error.withValues(alpha: 0.7)),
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
