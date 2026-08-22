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
  late final TextEditingController _styleController;
  late final TextEditingController _locationController;
  late final TextEditingController _priceController;
  late final TextEditingController _purchaseLocationController;
  late final TextEditingController _notesController;
  late int _acquiredDate;
  late bool _remindersEnabled;

  /// Stable key of the catalog species currently reflected by
  /// [_typeController]'s text, or null when the field holds free text (a
  /// custom, non-catalog species/variety, or the user has edited the field
  /// away from a picked species' display name). When non-null at submit
  /// time, this key — not the display text — is what gets persisted into
  /// `Plant.type`, so the stored value survives a later language switch.
  String? _selectedSpeciesKey;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nameController = TextEditingController(text: p?.name ?? '');
    _typeController = TextEditingController(text: p?.type ?? '');
    _styleController = TextEditingController(text: p?.style ?? '');
    _locationController = TextEditingController(text: p?.location ?? '');
    _priceController = TextEditingController(text: p?.price == null ? '' : _formatPrice(p!.price!));
    _purchaseLocationController = TextEditingController(text: p?.purchaseLocation ?? '');
    _notesController = TextEditingController(text: p?.notes ?? '');
    _acquiredDate = p?.acquiredDate ?? DateTime.now().millisecondsSinceEpoch;
    _remindersEnabled = p?.remindersEnabled ?? true;
    _typeController.addListener(_onTypeTextChanged);
  }

  static String _formatPrice(double price) {
    return price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toString();
  }

  @override
  void dispose() {
    _typeController.removeListener(_onTypeTextChanged);
    _nameController.dispose();
    _typeController.dispose();
    _styleController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _purchaseLocationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Resolves the initial `Plant.type` (a stable key for plants saved after
  /// this change, or legacy free text/localized name for older ones) against
  /// the species catalog once a [BuildContext] is available, so an editing
  /// session that doesn't touch the species field still round-trips through
  /// the stable key on save rather than re-freezing legacy text.
  bool _didResolveInitialType = false;
  void _resolveInitialTypeIfNeeded() {
    if (_didResolveInitialType) return;
    _didResolveInitialType = true;
    final initialType = widget.initial?.type;
    if (initialType == null || initialType.isEmpty) return;
    final species = SpeciesRegistry.find(initialType);
    if (species != null) {
      _selectedSpeciesKey = species.key;
      _typeController.text = species.localizedCommonName(context);
    }
  }

  void _onTypeTextChanged() {
    if (_selectedSpeciesKey == null) return;
    final species = SpeciesRegistry.find(_selectedSpeciesKey!);
    if (species == null || _typeController.text != species.localizedCommonName(context)) {
      _selectedSpeciesKey = null;
    }
  }

  Future<void> _pickSpecies() async {
    final species = await showDialog<BonsaiSpecies>(
      context: context,
      builder: (_) => const SpeciesPickerDialog(),
    );
    if (species != null && mounted) {
      setState(() {
        _selectedSpeciesKey = species.key;
        _typeController.text = species.localizedCommonName(context);
      });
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
    // Persist the stable species key when the field still reflects a picked
    // species, so `Plant.type` survives a later language switch; otherwise
    // fall back to whatever free text the user typed (a custom variety).
    final type = _selectedSpeciesKey ?? _typeController.text.trim();
    final price = double.tryParse(_priceController.text.trim().replaceAll(',', '.'));
    final vm = AppScope.of(context);
    if (_isEditing) {
      final initial = widget.initial!;
      await vm.updatePlant(Plant(
        id: initial.id,
        name: name,
        type: type,
        location: _locationController.text.trim(),
        emoji: initial.emoji.isEmpty ? '🪴' : initial.emoji,
        addedDate: initial.addedDate,
        acquiredDate: _acquiredDate,
        profileImageUri: initial.profileImageUri,
        notes: _notesController.text.trim(),
        style: _styleController.text.trim(),
        price: price,
        purchaseLocation: _purchaseLocationController.text.trim(),
        remindersEnabled: _remindersEnabled,
      ));
    } else {
      await vm.addPlant(
        name: name,
        type: type,
        location: _locationController.text.trim(),
        emoji: '🪴',
        acquiredDate: _acquiredDate,
        notes: _notesController.text.trim(),
        style: _styleController.text.trim(),
        price: price,
        purchaseLocation: _purchaseLocationController.text.trim(),
        remindersEnabled: _remindersEnabled,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    _resolveInitialTypeIfNeeded();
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
              controller: _styleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantStyleLabel,
                hintText: l10n.dialogAddPlantStylePlaceholder,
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
              controller: _purchaseLocationController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantPurchaseLocationLabel,
              ),
            ),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.dialogAddPlantPriceLabel,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.notifications_active, color: kPolishPrimary),
              title: Text(l10n.dialogAddPlantRemindersTitle),
              subtitle: Text(l10n.dialogAddPlantRemindersDesc,
                  style: const TextStyle(fontSize: 12, color: kSoftGray)),
              value: _remindersEnabled,
              onChanged: (value) => setState(() => _remindersEnabled = value),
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
