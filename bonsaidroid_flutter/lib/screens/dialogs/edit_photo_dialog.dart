import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../widgets/stored_image.dart';
import 'bonsai_date_picker.dart';
import 'dialog_shell.dart';

/// Edit an evolution photo's date/notes. The image itself is read-only —
/// matches native `EditPhotoDialog` (no re-pick UI).
class EditPhotoDialog extends StatefulWidget {
  const EditPhotoDialog({super.key, required this.photo});

  final PlantPhoto photo;

  @override
  State<EditPhotoDialog> createState() => _EditPhotoDialogState();
}

class _EditPhotoDialogState extends State<EditPhotoDialog> {
  late int _addedDate;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _addedDate = widget.photo.addedDate;
    _notesController = TextEditingController(text: widget.photo.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showBonsaiDatePicker(
        context: context, initialDateMillis: _addedDate);
    if (picked != null) setState(() => _addedDate = picked);
  }

  Future<void> _submit() async {
    await AppScope.of(context).updatePlantPhoto(widget.photo.copyWith(
      addedDate: _addedDate,
      notes: _notesController.text.trim(),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppFormDialog(
      title: l10n.editPhotoTitle,
      confirmLabel: l10n.btnSave,
      onConfirm: _submit,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 140,
            width: double.infinity,
            child: StoredImage(uri: widget.photo.imageUri),
          ),
        ),
        DateTriggerField(
          label: l10n.photoDateLabel,
          dateMillis: _addedDate,
          onTap: _pickDate,
        ),
        TextField(
          controller: _notesController,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.dialogAddPhotoNotesLabel),
        ),
      ],
    );
  }
}
