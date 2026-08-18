import 'dart:io';

import 'package:flutter/material.dart';

/// Renders an image from a stored URI that's either a real file path (photos
/// picked via camera/gallery) or, if the app ever bundles one again, an
/// `assets/...` Flutter asset — both are stored in the same `imageUri`
/// string field.
class StoredImage extends StatelessWidget {
  const StoredImage({
    super.key,
    required this.uri,
    this.fit = BoxFit.cover,
  });

  final String uri;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (uri.startsWith('assets/')) {
      return Image.asset(uri, fit: fit, errorBuilder: _errorBuilder);
    }
    return Image.file(File(uri), fit: fit, errorBuilder: _errorBuilder);
  }

  Widget _errorBuilder(BuildContext context, Object error, StackTrace? stackTrace) {
    return Container(
      color: Colors.black12,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }
}
