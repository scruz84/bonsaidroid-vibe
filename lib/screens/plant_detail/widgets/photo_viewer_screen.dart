import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models.dart';
import '../../../widgets/stored_image.dart';

/// Opens [PhotoViewerScreen] focused on the plant's current profile photo,
/// matched against [photos] by URI (same evolution-photos list the Fotos tab
/// shows, sorted the same way so swiping lands on the same order). No-op if
/// the plant has no profile photo set or it's no longer among [photos].
void openProfilePhotoViewer(
    BuildContext context, Plant plant, List<PlantPhoto> photos) {
  final uri = plant.profileImageUri;
  if (uri == null || uri.isEmpty) return;
  final sorted = [...photos]..sort((a, b) => b.addedDate.compareTo(a.addedDate));
  final index = sorted.indexWhere((p) => p.imageUri == uri);
  if (index == -1) return;
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => PhotoViewerScreen(photos: sorted, initialIndex: index),
  ));
}

/// Full-screen, swipeable, pinch-to-zoom viewer for a plant's evolution
/// photos, opened from a thumbnail tap in the Fotos tab. [photos] is the
/// already-sorted list shown there, so swiping steps through the same order;
/// [initialIndex] is the tapped photo's position within it.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.photos,
    required this.initialIndex,
  });

  final List<PlantPhoto> photos;
  final int initialIndex;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_currentIndex];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.photos.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final p = widget.photos[index];
              return InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: Hero(
                    tag: 'photo-${p.id}',
                    child: StoredImage(uri: p.imageUri, fit: BoxFit.contain),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xB2000000), Colors.transparent],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('dd/MM/yyyy')
                          .format(DateTime.fromMillisecondsSinceEpoch(photo.addedDate)),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    if (photo.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(photo.notes,
                          style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                    if (widget.photos.length > 1) ...[
                      const SizedBox(height: 8),
                      Text('${_currentIndex + 1} / ${widget.photos.length}',
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
