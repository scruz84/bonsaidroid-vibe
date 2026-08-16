import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Tap-a-star-to-set 1-5 health rating, reused by the add and edit log
/// dialogs.
class StarRatingRow extends StatelessWidget {
  const StarRatingRow({
    super.key,
    required this.rating,
    required this.onChanged,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final filled = starValue <= rating;
        return IconButton(
          onPressed: () => onChanged(starValue),
          icon: Icon(
            filled ? Icons.star : Icons.star_border,
            color: filled ? kPolishPrimary : kSoftGray.withValues(alpha: 0.4),
          ),
          tooltip: AppLocalizations.of(context)!.accessibilityStarRating(starValue),
        );
      }),
    );
  }
}
