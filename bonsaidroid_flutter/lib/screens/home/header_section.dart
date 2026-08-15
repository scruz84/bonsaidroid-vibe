import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Large-title header shown atop every tab — title + subtitle text pair.
class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 32, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500, color: kSoftGray)),
        ],
      ),
    );
  }
}
