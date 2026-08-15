import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';

/// Shows the platform date picker seeded at [initialDateMillis], returning
/// the picked date in epoch milliseconds, or null if cancelled.
Future<int?> showBonsaiDatePicker({
  required BuildContext context,
  required int initialDateMillis,
}) async {
  final initial = DateTime.fromMillisecondsSinceEpoch(initialDateMillis);
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(1970),
    lastDate: DateTime(2100),
  );
  if (picked == null) return null;
  return picked.millisecondsSinceEpoch;
}

/// A read-only, tap-to-open field showing a formatted date — mirrors the
/// native "disabled text field wrapped in a clickable box" trigger pattern.
class DateTriggerField extends StatelessWidget {
  const DateTriggerField({
    super.key,
    required this.label,
    required this.dateMillis,
    required this.onTap,
  });

  final String label;
  final int dateMillis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.fromMillisecondsSinceEpoch(dateMillis);
    final formatted = DateFormat('dd/MM/yyyy').format(date);
    return InkWell(
      borderRadius: BorderRadius.circular(kFieldRadius),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today,
              color: kPolishPrimary, size: 20),
        ),
        child: Text(formatted),
      ),
    );
  }
}
