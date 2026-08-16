import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Same chrome as [SettingsItemCard] but with a trailing [Switch] instead of
/// a chevron, and the whole row toggles it.
class SettingsToggleCard extends StatelessWidget {
  const SettingsToggleCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.checked,
    required this.onChanged,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(description,
                        style: const TextStyle(fontSize: 12, color: kSoftGray)),
                  ],
                ),
              ),
              Switch(
                value: checked,
                onChanged: onChanged,
                activeThumbColor: Colors.white,
                activeTrackColor: kPolishPrimary,
                inactiveThumbColor: kSoftGray,
                inactiveTrackColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
