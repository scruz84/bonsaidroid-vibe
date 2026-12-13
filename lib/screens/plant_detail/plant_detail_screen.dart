import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/species_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stored_image.dart';
import '../dialogs/plant_form_dialog.dart';
import 'chronology_tab.dart';
import 'photos_tab.dart';
import 'summary_tab.dart';
import 'widgets/photo_viewer_screen.dart';

/// Full-screen plant detail route — native shows this as a full-screen
/// `Dialog` overlay; Flutter's pushed route is the natural equivalent.
/// Always looks up the live [Plant] by id from [AppViewModel.plants] so
/// edits made elsewhere (or in this screen) reflect immediately, and pops
/// automatically if the plant gets deleted while this screen is open.
class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({super.key, required this.plantId});

  final int plantId;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<PlantPhoto> _photos = [];
  bool _photosLoaded = false;
  bool _didInitPhotos = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // AppScope.of(context) can't be called from initState(), only from
    // build()/didChangeDependencies() onward — fetch once here instead.
    if (!_didInitPhotos) {
      _didInitPhotos = true;
      _loadPhotos();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPhotos() async {
    final vm = AppScope.of(context);
    final photos = await vm.getPhotosForPlant(widget.plantId);
    if (mounted) {
      setState(() {
        _photos = photos;
        _photosLoaded = true;
      });
    }
  }

  Future<void> _confirmDeletePlant(Plant plant) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: Text(l10n.dialogDeletePlantTitle),
        content: Text(l10n.dialogDeletePlantMessage(plant.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.btnCancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.btnDelete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // No explicit pop here: deleting removes this plant from vm.plants,
      // which build()'s "plant no longer found" branch below already
      // detects and pops for — same safety net that handles the plant
      // being deleted elsewhere while this screen is open. An explicit
      // pop here raced with that safety net (both firing for this same
      // deletion) and crashed the navigator from a double pop.
      await vm.deletePlant(plant.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    Plant? plant;
    for (final p in vm.plants) {
      if (p.id == widget.plantId) {
        plant = p;
        break;
      }
    }

    if (plant == null) {
      // Deleted elsewhere while this screen was open — pop back out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    final livePlant = plant;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => openProfilePhotoViewer(context, livePlant, _photos),
              child: _HeaderAvatar(plant: livePlant),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    livePlant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    livePlant.type.isEmpty
                        ? l10n.plantNoType
                        : SpeciesRegistry.displayName(livePlant.type, context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kSoftGray),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: kPolishPrimary),
            tooltip: l10n.accessibilityEditPlant,
            onPressed: () =>
                showDialog(context: context, builder: (_) => PlantFormDialog(initial: livePlant)),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
            tooltip: l10n.accessibilityDeletePlant,
            onPressed: () => _confirmDeletePlant(livePlant),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: const Icon(Icons.info_outline, size: 16), text: l10n.tabSummary),
            Tab(icon: const Icon(Icons.history, size: 16), text: l10n.tabChronology),
            Tab(icon: const Icon(Icons.photo_library_outlined, size: 16), text: l10n.tabPhotos),
          ],
        ),
      ),
      // Keep tab content above the system navigation bar (Android
      // edge-to-edge / iOS home indicator).
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            SummaryTab(plant: livePlant, photos: _photos),
            ChronologyTab(
              plant: livePlant,
              photos: _photos,
              photosLoaded: _photosLoaded,
              onPhotosChanged: _loadPhotos,
            ),
            PhotosTab(
              plant: livePlant,
              photos: _photos,
              photosLoaded: _photosLoaded,
              onPhotosChanged: _loadPhotos,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderAvatar extends StatelessWidget {
  const _HeaderAvatar({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final uri = plant.profileImageUri;
    if (uri != null && uri.isNotEmpty) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
            shape: BoxShape.circle, border: Border.all(color: kPolishPrimary, width: 1)),
        clipBehavior: Clip.antiAlias,
        child: StoredImage(uri: uri),
      );
    }
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primaryContainer),
      child: Text(plant.emoji, style: const TextStyle(fontSize: 18)),
    );
  }
}
