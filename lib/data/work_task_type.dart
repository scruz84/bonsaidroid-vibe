import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Work task types for maintenance, with a stable machine key, an emoji, a
/// Spanish fallback label (kept as the enum's compile-time default; UI code
/// should call [WorkTaskTypeLocalization.localizedLabel] instead), a
/// distinct icon/color per type, and a lookup that tolerates the localized
/// display names stored in older logs.
enum WorkTaskType {
  watering(
    'WATERING',
    '💧',
    'Riego',
    Icons.water_drop,
    Color(0xFF2E86DE),
  ),
  fertilizing(
    'FERTILIZING',
    '🧪',
    'Abonado',
    Icons.science,
    Color(0xFF9C6B30),
  ),
  pruning(
    'PRUNING',
    '✂️',
    'Poda',
    Icons.content_cut,
    Color(0xFFC85A32),
  ),
  pinching(
    'PINCHING',
    '🤏',
    'Pinzado',
    Icons.local_florist,
    Color(0xFFD46A9F),
  ),
  wiring(
    'WIRING',
    '➰',
    'Alambrado',
    Icons.build,
    Color(0xFF5B6B73),
  ),
  defoliation(
    'DEFOLIATION',
    '🍃',
    'Defoliado',
    Icons.eco,
    Color(0xFF5E8C71),
  ),
  repotting(
    'REPOTTING',
    '🪴',
    'Transplante',
    Icons.yard,
    Color(0xFF3A6931),
  ),
  cleaning(
    'CLEANING',
    '🧼',
    'Limpieza',
    Icons.cleaning_services,
    Color(0xFF2E9C9C),
  ),
  woodwork(
    'WOODWORK',
    '🪵',
    'Trabajo en madera',
    Icons.park,
    Color(0xFF8B5E34),
  ),
  spraying(
    'SPRAYING',
    '💨',
    'Fumigado',
    Icons.air,
    Color(0xFF4FA8D8),
  ),
  other(
    'OTHER',
    '📝',
    'Otro',
    Icons.assignment,
    Color(0xFF73796E),
  );

  const WorkTaskType(this.key, this.emoji, this.label, this.icon, this.color);

  final String key;
  final String emoji;
  final String label;
  final IconData icon;
  final Color color;

  /// Maps an arbitrary stored task string (which may be a display name in any
  /// supported language, with or without emoji) to the closest [WorkTaskType].
  static WorkTaskType fromString(String raw) {
    final upper = raw.toUpperCase();
    if (upper.contains('WATER') || upper.contains('RIEGO') ||
        upper.contains('ARROSAGE') || upper.contains('ANNAFFI')) {
      return watering;
    }
    if (upper.contains('FERTILIZ') || upper.contains('ABONADO') ||
        upper.contains('ENGRAIS') || upper.contains('CONCIM')) {
      return fertilizing;
    }
    // Checked before pruning: French "Rempotage" (repotting) contains "POTA"
    // (pruning's Spanish/Italian "poda"/"potatura" check), so it must be
    // matched here first or it's misclassified as pruning below.
    if (upper.contains('REPOT') || upper.contains('TRANSPL') ||
        upper.contains('REMPOT') || upper.contains('RINVAS')) {
      return repotting;
    }
    if (upper.contains('PRUN') || upper.contains('PODA') ||
        upper.contains('TAILLE') || upper.contains('POTA')) {
      return pruning;
    }
    if (upper.contains('PINCH') || upper.contains('PINZ') || upper.contains('PINCE')) {
      return pinching;
    }
    if (upper.contains('WIR') || upper.contains('ALAMB') || upper.contains('LIGA') ||
        upper.contains('LEGAT')) {
      return wiring;
    }
    // DEFOL alone misses French "Défoliation" (the accented É breaks the
    // plain-ASCII match) and Italian "Defogliazione" (doesn't contain
    // "DEFOL" at all).
    if (upper.contains('DEFOL') || upper.contains('DÉFOL') || upper.contains('DEFOGL')) {
      return defoliation;
    }
    if (upper.contains('CLEAN') || upper.contains('LIMP') ||
        upper.contains('NETTOY') || upper.contains('PULIZ')) {
      return cleaning;
    }
    if (upper.contains('WOOD') || upper.contains('MADERA') ||
        upper.contains('BOIS') || upper.contains('LEGNO')) {
      return woodwork;
    }
    if (upper.contains('SPRAY') || upper.contains('FUMIG') ||
        upper.contains('TRAITEMENT') || upper.contains('TRATTAM')) {
      return spraying;
    }
    return other;
  }
}

/// Locale-aware display text for [WorkTaskType], resolved through the
/// generated [AppLocalizations] rather than the enum's hardcoded Spanish
/// [WorkTaskType.label]. Storage sites (inserting a [WorkTaskType] into a
/// work log's `taskType` field) use these too, so newly-recorded logs store
/// text in whatever language is active — [WorkTaskType.fromString] already
/// tolerates stored strings in any of the 4 supported languages.
extension WorkTaskTypeLocalization on WorkTaskType {
  String localizedLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      WorkTaskType.watering => l10n.taskTypeWatering,
      WorkTaskType.fertilizing => l10n.taskTypeFertilizing,
      WorkTaskType.pruning => l10n.taskTypePruning,
      WorkTaskType.pinching => l10n.taskTypePinching,
      WorkTaskType.wiring => l10n.taskTypeWiring,
      WorkTaskType.defoliation => l10n.taskTypeDefoliation,
      WorkTaskType.repotting => l10n.taskTypeRepotting,
      WorkTaskType.cleaning => l10n.taskTypeCleaning,
      WorkTaskType.woodwork => l10n.taskTypeWoodwork,
      WorkTaskType.spraying => l10n.taskTypeSpraying,
      WorkTaskType.other => l10n.taskTypeOther,
    };
  }

  String localizedLabelWithEmoji(BuildContext context) =>
      '${localizedLabel(context)} $emoji';
}
