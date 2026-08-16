import 'package:flutter/material.dart';

import '../../data/work_task_type.dart';
import '../../theme/app_theme.dart';

/// Single-select horizontally-scrolling chip row over all [WorkTaskType]
/// values, reused by both the add and edit log dialogs.
class TaskTypeChipRow extends StatelessWidget {
  const TaskTypeChipRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final WorkTaskType selected;
  final ValueChanged<WorkTaskType> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: WorkTaskType.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final type = WorkTaskType.values[index];
          final isSelected = type == selected;
          return InkWell(
            borderRadius: BorderRadius.circular(kFieldRadius),
            onTap: () => onSelected(type),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? kPolishAccent : Colors.transparent,
                borderRadius: BorderRadius.circular(kFieldRadius),
                border: Border.all(
                  color: isSelected
                      ? kPolishPrimary
                      : kSoftGray.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(type.icon,
                      size: 18,
                      color: isSelected ? kPolishPrimary : kSoftGray),
                  const SizedBox(width: 6),
                  Text(type.localizedLabel(context)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
