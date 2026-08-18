import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/species_registry.dart';
import '../../data/work_task_type.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';
import 'bonsai_date_picker.dart';
import 'dialog_shell.dart';
import 'star_rating_row.dart';
import 'task_type_chip_row.dart';

/// Register a work/care log against one or more plants. Multi-select
/// checklist, single-select task-type, tap-to-set 5-star rating, date, notes
/// — matches native `AddLogDialog`. If [preselectedPlant] is set (e.g.
/// opened from a plant's own detail screen), only it is pre-checked.
class AddLogDialog extends StatefulWidget {
  const AddLogDialog({super.key, required this.plants, this.preselectedPlant});

  final List<Plant> plants;
  final Plant? preselectedPlant;

  @override
  State<AddLogDialog> createState() => _AddLogDialogState();
}

class _AddLogDialogState extends State<AddLogDialog> {
  late Set<int> _selectedPlantIds;
  WorkTaskType _taskType = WorkTaskType.watering;
  int _workDate = DateTime.now().millisecondsSinceEpoch;
  int _rating = 5;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.preselectedPlant != null) {
      _selectedPlantIds = {widget.preselectedPlant!.id};
    } else if (widget.plants.isNotEmpty) {
      _selectedPlantIds = {widget.plants.first.id};
    } else {
      _selectedPlantIds = {};
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showBonsaiDatePicker(
        context: context, initialDateMillis: _workDate);
    if (picked != null) setState(() => _workDate = picked);
  }

  Future<void> _submit() async {
    final selectedPlants =
        widget.plants.where((p) => _selectedPlantIds.contains(p.id)).toList();
    if (selectedPlants.isEmpty) return;
    await AppScope.of(context).addWorkLogsForPlants(
      plants: selectedPlants,
      taskType: _taskType.localizedLabelWithEmoji(context),
      notes: _notesController.text,
      rating: _rating,
      workDate: _workDate,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allSelected = widget.plants.isNotEmpty &&
        _selectedPlantIds.length == widget.plants.length;

    return AppFormDialog(
      title: l10n.dialogAddLogTitle,
      confirmLabel: l10n.btnRegister,
      onConfirm: _selectedPlantIds.isEmpty ? null : _submit,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(l10n.dialogAddLogPlantsLabel,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kSoftGray)),
            ),
            TextButton(
              onPressed: () => setState(() {
                _selectedPlantIds = allSelected
                    ? {}
                    : widget.plants.map((p) => p.id).toSet();
              }),
              child: Text(allSelected
                  ? l10n.dialogAddLogDeselectAll
                  : l10n.dialogAddLogSelectAll(widget.plants.length)),
            ),
          ],
        ),
        Container(
          constraints: const BoxConstraints(maxHeight: 130),
          decoration: BoxDecoration(
            color: kSoftGray.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(kFieldRadius),
            border: Border.all(color: kSoftGray.withValues(alpha: 0.3)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.plants.length,
              itemBuilder: (context, index) {
                final plant = widget.plants[index];
                final checked = _selectedPlantIds.contains(plant.id);
                return CheckboxListTile(
                  dense: true,
                  value: checked,
                  onChanged: (value) => setState(() {
                    if (value ?? false) {
                      _selectedPlantIds.add(plant.id);
                    } else {
                      _selectedPlantIds.remove(plant.id);
                    }
                  }),
                  secondary: _PlantAvatar(plant: plant),
                  title: Text(
                    plant.name,
                    style: TextStyle(
                        fontWeight:
                            checked ? FontWeight.bold : FontWeight.normal),
                  ),
                  subtitle: plant.type.isEmpty
                      ? null
                      : Text(SpeciesRegistry.displayName(plant.type, context),
                          style: const TextStyle(
                              fontSize: 12, color: kSoftGray)),
                );
              },
            ),
          ),
        ),
        Text(l10n.dialogAddLogTypeLabel,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: kSoftGray)),
        TaskTypeChipRow(
          selected: _taskType,
          onSelected: (t) => setState(() => _taskType = t),
        ),
        DateTriggerField(
          label: l10n.dialogAddLogDateLabel,
          dateMillis: _workDate,
          onTap: _pickDate,
        ),
        Text(l10n.dialogAddLogHealthLabel,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: kSoftGray)),
        StarRatingRow(
          rating: _rating,
          onChanged: (v) => setState(() => _rating = v),
        ),
        TextField(
          controller: _notesController,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.dialogAddLogNotesLabel,
            hintText: l10n.dialogAddLogNotesPlaceholder,
          ),
        ),
      ],
    );
  }
}

/// Small circular plant thumbnail for the plant checklist — the plant's own
/// profile photo when it has one, falling back to its emoji (matches the
/// avatar shown for the plant everywhere else in the app: plant cards, the
/// detail screen header, and its summary tab).
class _PlantAvatar extends StatelessWidget {
  const _PlantAvatar({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final uri = plant.profileImageUri;
    if (uri != null && uri.isNotEmpty) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
            shape: BoxShape.circle, border: Border.all(color: kPolishPrimary, width: 1)),
        clipBehavior: Clip.antiAlias,
        child: StoredImage(uri: uri),
      );
    }
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle, color: Theme.of(context).colorScheme.primaryContainer),
      child: Text(plant.emoji, style: const TextStyle(fontSize: 18)),
    );
  }
}
