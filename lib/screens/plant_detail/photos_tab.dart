import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';
import '../dialogs/add_photo_dialog.dart';
import '../dialogs/edit_photo_dialog.dart';
import 'widgets/photo_viewer_screen.dart';

/// "Fotos" tab: single-column list of large photo cards (matches native —
/// not a grid), each with overlaid edit/delete buttons and a "set as
/// profile" action. [photos]/[onPhotosChanged] are owned by
/// [PlantDetailScreen] so this stays in sync with the Cronología tab.
class PhotosTab extends StatelessWidget {
  const PhotosTab({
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
    final l10n = AppLocalizations.of(context)!;
    final sorted = [...photos]..sort((a, b) => b.addedDate.compareTo(a.addedDate));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.titleBonsaiPhotos.toUpperCase(),
                  style: const TextStyle(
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
                onPressed: () async {
                  await showDialog(
                      context: context, builder: (_) => AddPhotoDialog(plant: plant));
                  onPhotosChanged();
                },
                icon: const Icon(Icons.camera_alt, size: 16),
                label: Text(l10n.btnAddPhoto),
              ),
            ],
          ),
        ),
        Expanded(
          child: !photosLoaded
              ? const Center(child: CircularProgressIndicator())
              : sorted.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.photo_library_outlined, size: 48, color: kSoftGray),
                            const SizedBox(height: 12),
                            Text(
                              l10n.emptyPhotosDesc,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: kSoftGray),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: sorted.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final photo = sorted[index];
                        return _PhotoCard(
                          photo: photo,
                          onTapImage: () => _openViewer(context, sorted, index),
                          onEdit: () async {
                            await showDialog(
                                context: context,
                                builder: (_) => EditPhotoDialog(photo: photo));
                            onPhotosChanged();
                          },
                          onDelete: () => _confirmDelete(context, photo),
                          onSetAsProfile: () => _setAsProfile(context, photo),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _openViewer(BuildContext context, List<PlantPhoto> photos, int index) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PhotoViewerScreen(photos: photos, initialIndex: index),
    ));
  }

  Future<void> _confirmDelete(BuildContext context, PlantPhoto photo) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: Text(l10n.dialogDeletePhotoTitle),
        content: Text(l10n.dialogDeletePhotoMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.btnCancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.btnDelete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.deletePlantPhoto(photo.id);
      onPhotosChanged();
    }
  }

  Future<void> _setAsProfile(BuildContext context, PlantPhoto photo) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    await vm.updatePlantProfilePhoto(plant.id, photo.imageUri);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.toastProfilePhotoUpdated)),
      );
    }
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photo,
    required this.onTapImage,
    required this.onEdit,
    required this.onDelete,
    required this.onSetAsProfile,
  });

  final PlantPhoto photo;
  final VoidCallback onTapImage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetAsProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kFieldRadius),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: onTapImage,
                child: Hero(
                  tag: 'photo-${photo.id}',
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: StoredImage(uri: photo.imageUri),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    DateFormat('dd/MM/yyyy')
                        .format(DateTime.fromMillisecondsSinceEpoch(photo.addedDate)),
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Row(
                  children: [
                    _RoundIconButton(icon: Icons.edit, onTap: onEdit, iconColor: Colors.white),
                    const SizedBox(width: 6),
                    _RoundIconButton(
                        icon: Icons.delete,
                        onTap: onDelete,
                        iconColor: const Color(0xFFFF8A80)),
                  ],
                ),
              ),
            ],
          ),
          if (photo.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Text(photo.notes, style: const TextStyle(fontSize: 13)),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onSetAsProfile,
              icon: const Icon(Icons.star, size: 16, color: kPolishPrimary),
              label: Text(l10n.setAsProfilePhoto,
                  style: const TextStyle(color: kPolishPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton(
      {required this.icon, required this.onTap, required this.iconColor});

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration:
            BoxDecoration(color: Colors.black.withValues(alpha: 0.65), shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }
}
