import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';
import 'bonsai_date_picker.dart';
import 'dialog_shell.dart';

const _presetImages = [
  'assets/images/plant_hero.jpg',
  'assets/images/plant_icon.jpg',
];

/// Add an evolution photo: gallery/camera pick (via image_picker) or one of
/// 2 bundled illustration presets, plus date and notes. Matches native
/// `AddPhotoDialog` — EXIF-based auto-date-fill is an explicit scope cut
/// (would need a new dependency for one edge behavior); date always
/// defaults to today and the user can still edit it.
class AddPhotoDialog extends StatefulWidget {
  const AddPhotoDialog({super.key, required this.plant});

  final Plant plant;

  @override
  State<AddPhotoDialog> createState() => _AddPhotoDialogState();
}

class _AddPhotoDialogState extends State<AddPhotoDialog> {
  String? _selectedUri;
  int _addedDate = DateTime.now().millisecondsSinceEpoch;
  final _notesController = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (file != null) setState(() => _selectedUri = file.path);
  }

  Future<void> _pickFromCamera() async {
    final file = await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (file != null) setState(() => _selectedUri = file.path);
  }

  Future<void> _pickDate() async {
    final picked = await showBonsaiDatePicker(
        context: context, initialDateMillis: _addedDate);
    if (picked != null) setState(() => _addedDate = picked);
  }

  Future<void> _submit() async {
    if (_selectedUri == null) return;
    await AppScope.of(context).addPlantPhoto(
      plantId: widget.plant.id,
      imageUri: _selectedUri!,
      notes: _notesController.text,
      addedDate: _addedDate,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppFormDialog(
      title: l10n.dialogAddPhotoTitle,
      confirmLabel: l10n.btnRegister,
      onConfirm: _selectedUri == null ? null : _submit,
      children: [
        if (_selectedUri == null) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: Text(l10n.btnGallery),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickFromCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(l10n.btnCamera),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.dialogAddPhotoOptionOr,
              style: const TextStyle(fontSize: 12, color: kSoftGray)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final preset in _presetImages) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(kFieldRadius),
                  onTap: () => setState(() => _selectedUri = preset),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(kFieldRadius),
                      border: Border.all(color: kPolishPrimary.withValues(alpha: 0.3)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: StoredImage(uri: preset),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ] else
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(kFieldRadius),
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: StoredImage(uri: _selectedUri!),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _selectedUri = null),
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        DateTriggerField(
          label: l10n.photoDateLabel,
          dateMillis: _addedDate,
          onTap: _pickDate,
        ),
        TextField(
          controller: _notesController,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.dialogAddPhotoNotesLabel,
            hintText: l10n.dialogAddPhotoNotesPlaceholder,
          ),
        ),
      ],
    );
  }
}
