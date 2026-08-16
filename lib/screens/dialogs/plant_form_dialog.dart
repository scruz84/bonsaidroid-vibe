import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/species_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import 'bonsai_date_picker.dart';
import 'dialog_shell.dart';
import 'species_picker_dialog.dart';

/// Add/edit plant form. Native has two dialogs (AddPlantDialog / stock
/// AlertDialog EditPlantDialog) with the same fields but different chrome;
/// this collapses both into one widget with unified styling — pass
/// [initial] to edit an existing plant, or omit it to create a new one.
class PlantFormDialog extends StatefulWidget {
  const PlantFormDialog({super.key, this.initial});

  final Plant? initial;

  @override
  State<PlantFormDialog> createState() => _PlantFormDialogState();
}

class _PlantFormDialogState extends State<PlantFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  late int _acquiredDate;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nameController = TextEditingController(text: p?.name ?? '');
    _typeController = TextEditingController(text: p?.type ?? '');
    _locationController = TextEditingController(text: p?.location ?? '');
    _notesController = TextEditingController(text: p?.notes ?? '');
    _acquiredDate = p?.acquiredDate ?? DateTime.now().millisecondsSinceEpoch;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickSpecies() async {
    final species = await showDialog<BonsaiSpecies>(
      context: context,
      builder: (_) => const SpeciesPickerDialog(),
    );
    if (species != null && mounted) {
      setState(() => _typeController.text = species.localizedCommonName(context));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showBonsaiDatePicker(
        context: context, initialDateMillis: _acquiredDate);
    if (picked != null) setState(() => _acquiredDate = picked);
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final vm = AppScope.of(context);
    if (_isEditing) {
      final initial = widget.initial!;
      await vm.updatePlant(Plant(
        id: initial.id,
        name: name,
        type: _typeController.text.trim(),
        location: _locationController.text.trim(),
        emoji: initial.emoji.isEmpty ? '🪴' : initial.emoji,
        addedDate: initial.addedDate,
        acquiredDate: _acquiredDate,
        profileImageUri: initial.profileImageUri,
        notes: _notesController.text.trim(),
      ));
    } else {
      await vm.addPlant(
        name: name,
        type: _typeController.text.trim(),
        location: _locationController.text.trim(),
        emoji: '🪴',
        acquiredDate: _acquiredDate,
        notes: _notesController.text.trim(),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _nameController,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        return AppFormDialog(
          title: _isEditing ? l10n.editPlantTitle : l10n.dialogAddPlantTitle,
          confirmLabel: _isEditing ? l10n.btnSave : l10n.btnSavePlant,
          onConfirm: _nameController.text.trim().isEmpty ? null : _submit,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantNameLabel,
                hintText: l10n.dialogAddPlantNamePlaceholder,
              ),
            ),
            TextField(
              controller: _typeController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantTypeLabel,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.list, color: kPolishPrimary),
                  onPressed: _pickSpecies,
                ),
              ),
            ),
            TextField(
              controller: _locationController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantLocationLabel,
              ),
            ),
            DateTriggerField(
              label: l10n.dialogAddPlantAcquiredDateLabel,
              dateMillis: _acquiredDate,
              onTap: _pickDate,
            ),
            TextField(
              controller: _notesController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantNotesLabel,
              ),
            ),
          ],
        );
      },
    );
  }
}
