import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';

/// Pick a plant's profile photo from its existing evolution photos, or clear
/// it — matches native `ChangeProfilePhotoDialog` exactly: no independent
/// picker, profile photos only ever come from photos already added via
/// [AddPhotoDialog].
class ChangeProfilePhotoDialog extends StatelessWidget {
  const ChangeProfilePhotoDialog(
      {super.key, required this.plant, required this.photos});

  final Plant plant;
  final List<PlantPhoto> photos;

  Future<void> _select(BuildContext context, String? uri) async {
    final l10n = AppLocalizations.of(context)!;
    await AppScope.of(context).updatePlantProfilePhoto(plant.id, uri);
    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.toastProfilePhotoUpdated)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(l10n.changeProfilePhotoTitle),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (photos.isNotEmpty) ...[
                Text(l10n.selectFromEvolutionPhotos,
                    style: const TextStyle(fontSize: 13, color: kSoftGray)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 70,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      final active = plant.profileImageUri == photo.imageUri;
                      return InkWell(
                        borderRadius: BorderRadius.circular(kFieldRadius),
                        onTap: () => _select(context, photo.imageUri),
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(kFieldRadius),
                            border: Border.all(
                                color:
                                    active ? kPolishPrimary : Colors.transparent,
                                width: 3),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: StoredImage(uri: photo.imageUri),
                        ),
                      );
                    },
                  ),
                ),
              ] else
                Text(
                  l10n.noEvolutionPhotosAvailable,
                  style: const TextStyle(fontSize: 13, color: kSoftGray),
                ),
              if (plant.profileImageUri != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _select(context, null),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    icon: const Icon(Icons.delete),
                    label: Text(l10n.btnRemoveCurrentProfilePhoto),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.btnCancel),
        ),
      ],
    );
  }
}
