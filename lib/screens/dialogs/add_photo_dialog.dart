import 'dart:io';

import 'package:exif/exif.dart';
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

/// EXIF's own date format, e.g. "2024:03:07 14:22:05" — not ISO-8601, so
/// DateTime.parse can't read it directly.
final _exifDateTimePattern =
    RegExp(r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})$');

/// Reads a picked image's EXIF capture date (falling back to the file's
/// generic EXIF datetime tag, then to "now" if neither is present or the
/// file has no EXIF data at all — e.g. a bundled preset illustration, or a
/// camera capture on a platform that doesn't tag it). Mirrors native's
/// `getPhotoInternalDate`, which tried `TAG_DATETIME_ORIGINAL` then
/// `TAG_DATETIME` and silently fell back on any failure.
Future<int> _resolvePhotoDate(String path) async {
  try {
    final bytes = await File(path).readAsBytes();
    final tags = await readExifFromBytes(bytes);
    final tag = tags['EXIF DateTimeOriginal'] ?? tags['Image DateTime'];
    final match =
        tag == null ? null : _exifDateTimePattern.firstMatch(tag.printable.trim());
    if (match != null) {
      return DateTime(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
        int.parse(match.group(4)!),
        int.parse(match.group(5)!),
        int.parse(match.group(6)!),
      ).millisecondsSinceEpoch;
    }
  } catch (_) {
    // Not a real file (e.g. a bundled preset asset path), unreadable, or no
    // EXIF data — fall back below, same as native's catch-and-ignore.
  }
  return DateTime.now().millisecondsSinceEpoch;
}

/// Add an evolution photo: gallery/camera pick (via image_picker) or one of
/// 2 bundled illustration presets, plus date and notes. Matches native
/// `AddPhotoDialog`, including EXIF-based auto-date-fill for the photo date
/// field — the user can still edit it manually afterwards.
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
    if (file != null) await _selectImage(file.path);
  }

  Future<void> _pickFromCamera() async {
    final file = await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (file != null) await _selectImage(file.path);
  }

  /// Sets the chosen image immediately, then resolves its EXIF capture date
  /// in the background and applies it once available.
  Future<void> _selectImage(String uri) async {
    setState(() => _selectedUri = uri);
    final date = await _resolvePhotoDate(uri);
    if (mounted) setState(() => _addedDate = date);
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
                  onTap: () => _selectImage(preset),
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
