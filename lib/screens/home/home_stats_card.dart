import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Banner card on the Logbook tab: at-a-glance counts instead of the old
/// ambiguous "weekly progress" percentage — how many plants you have, how
/// much work you've logged this week, and how many plants are overdue for
/// watering. Stats stack vertically, one per row, so each label always gets
/// its own full-width line (no cross-column alignment to fight).
class HomeStatsCard extends StatelessWidget {
  const HomeStatsCard({
    super.key,
    required this.plantsCount,
    required this.worksThisWeekCount,
    required this.wateringWarningsCount,
  });

  final int plantsCount;
  final int worksThisWeekCount;
  final int wateringWarningsCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final hasWarnings = wateringWarningsCount > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        elevation: 0,
        color: scheme.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.titleHomeSummary.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 6),
              _StatRow(
                icon: Icons.yard,
                value: plantsCount,
                label: l10n.statPlantsLabel,
                color: scheme.onPrimaryContainer,
              ),
              Divider(height: 12, color: scheme.onPrimaryContainer.withValues(alpha: 0.12)),
              _StatRow(
                icon: Icons.checklist,
                value: worksThisWeekCount,
                label: l10n.statWorksThisWeekLabel,
                color: scheme.onPrimaryContainer,
              ),
              Divider(height: 12, color: scheme.onPrimaryContainer.withValues(alpha: 0.12)),
              Tooltip(
                message: hasWarnings ? l10n.accessibilityWateringOverdue : '',
                child: _StatRow(
                  icon: hasWarnings ? Icons.warning_amber_rounded : Icons.water_drop,
                  value: wateringWarningsCount,
                  label: l10n.statWateringWarningsLabel,
                  color: hasWarnings ? scheme.error : scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: color.withValues(alpha: 0.85)),
          ),
        ),
        Text(
          '$value',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
