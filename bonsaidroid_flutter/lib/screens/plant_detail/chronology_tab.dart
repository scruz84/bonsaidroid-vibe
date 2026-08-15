import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../dialogs/add_log_dialog.dart';
import '../dialogs/edit_log_dialog.dart';
import '../dialogs/edit_photo_dialog.dart';
import '../home/widgets/work_log_card.dart';
import 'widgets/chronology_photo_card.dart';

abstract class _ChronologyItem {
  int get date;
}

class _LogItem extends _ChronologyItem {
  _LogItem(this.log);
  final PlantWorkLog log;
  @override
  int get date => log.workDate;
}

class _PhotoItem extends _ChronologyItem {
  _PhotoItem(this.photo);
  final PlantPhoto photo;
  @override
  int get date => photo.addedDate;
}

/// "Cronología" tab: merges work logs and evolution photos into one
/// reverse-chronological feed, matching native's sealed `ChronologyItem`.
/// [photos] and [onPhotosChanged] are owned by [PlantDetailScreen] so the
/// Fotos tab and this tab always agree on the same fetched list.
class ChronologyTab extends StatelessWidget {
  const ChronologyTab({
    super.key,
    required this.plant,
    required this.photos,
    required this.photosLoaded,
    required this.onPhotosChanged,
  });

  final Plant plant;
  final List<PlantPhoto> photos;
  final bool photosLoaded;
  final VoidCallback onPhotosChanged;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final logs = vm.workLogs.where((l) => l.plantId == plant.id);

    final items = <_ChronologyItem>[
      ...logs.map(_LogItem.new),
      ...photos.map(_PhotoItem.new),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'CRONOLOGÍA DE TRABAJOS',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: kSoftGray,
                      letterSpacing: 1),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kPolishPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kFieldRadius)),
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) =>
                      AddLogDialog(plants: [plant], preselectedPlant: plant),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Registrar trabajo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: !photosLoaded
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.history, size: 48, color: kSoftGray),
                            SizedBox(height: 12),
                            Text(
                              'No hay trabajos registrados en la cronología de esta planta.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: kSoftGray),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        if (item is _LogItem) {
                          return WorkLogCard(
                            log: item.log,
                            onEdit: () => showDialog(
                              context: context,
                              builder: (_) => EditLogDialog(log: item.log),
                            ),
                            onDelete: () => _confirmDeleteLog(context, item.log),
                          );
                        }
                        final photoItem = item as _PhotoItem;
                        return ChronologyPhotoCard(
                          photo: photoItem.photo,
                          onEdit: () async {
                            await showDialog(
                              context: context,
                              builder: (_) => EditPhotoDialog(photo: photoItem.photo),
                            );
                            onPhotosChanged();
                          },
                          onDelete: () => _confirmDeletePhoto(context, photoItem.photo),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteLog(BuildContext context, PlantWorkLog log) async {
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
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) await vm.deleteWorkLog(log.id);
  }

  Future<void> _confirmDeletePhoto(BuildContext context, PlantPhoto photo) async {
    final vm = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('¿Eliminar foto?'),
        content: const Text(
            '¿Estás seguro de que deseas eliminar esta foto de evolución?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.deletePlantPhoto(photo.id);
      onPhotosChanged();
    }
  }
}
