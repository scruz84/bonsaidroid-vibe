import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/work_task_type.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import 'bonsai_date_picker.dart';
import 'dialog_shell.dart';
import 'star_rating_row.dart';
import 'task_type_chip_row.dart';

/// Edit an existing work log. No plant selector (the plant association is
/// fixed) — matches native `EditWorkLogDialog`.
class EditLogDialog extends StatefulWidget {
  const EditLogDialog({super.key, required this.log});

  final PlantWorkLog log;

  @override
  State<EditLogDialog> createState() => _EditLogDialogState();
}

class _EditLogDialogState extends State<EditLogDialog> {
  late WorkTaskType _taskType;
  late int _workDate;
  late int _rating;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _taskType = WorkTaskType.fromString(widget.log.taskType);
    _workDate = widget.log.workDate;
    _rating = widget.log.rating;
    _notesController = TextEditingController(text: widget.log.notes);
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
    await AppScope.of(context).updateWorkLog(widget.log.copyWith(
      taskType: _taskType.localizedLabelWithEmoji(context),
      workDate: _workDate,
      rating: _rating,
      notes: _notesController.text.trim(),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppFormDialog(
      title: l10n.editLogTitle,
      confirmLabel: l10n.btnSave,
      onConfirm: _submit,
      children: [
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
          mainAxisAlignment: MainAxisAlignment.center,
        ),
        TextField(
          controller: _notesController,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.dialogAddLogNotesLabel),
        ),
      ],
    );
  }
}
