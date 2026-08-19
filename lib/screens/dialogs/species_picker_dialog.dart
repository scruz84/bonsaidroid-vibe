import 'package:flutter/material.dart';

import '../../data/species_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Search-as-you-type picker over [SpeciesRegistry.speciesList], matching
/// against common or scientific name. Returns the selected [BonsaiSpecies]
/// via [Navigator.pop], or null if cancelled.
class SpeciesPickerDialog extends StatefulWidget {
  const SpeciesPickerDialog({super.key});

  @override
  State<SpeciesPickerDialog> createState() => _SpeciesPickerDialogState();
}

class _SpeciesPickerDialogState extends State<SpeciesPickerDialog> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _query.trim().toLowerCase();
    final results = SpeciesRegistry.speciesList
        .where((s) =>
            query.isEmpty ||
            s.localizedCommonName(context).toLowerCase().contains(query) ||
            s.commonName.toLowerCase().contains(query) ||
            s.scientificName.toLowerCase().contains(query))
        .toList()
      ..sort((a, b) => _foldDiacritics(a.localizedCommonName(context))
          .compareTo(_foldDiacritics(b.localizedCommonName(context))));

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(kCardRadius)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 500),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.speciesPickerTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.speciesPickerSearch,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: results.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(l10n.speciesPickerEmpty,
                              style: const TextStyle(color: kSoftGray)),
                        ),
                      )
                    : ListView.separated(
                        key: const Key('speciesPickerList'),
                        shrinkWrap: true,
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final species = results[index];
                          return InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => Navigator.of(context).pop(species),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(species.localizedCommonName(context),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15)),
                                  Text(species.scientificName,
                                      style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                          fontSize: 12,
                                          color: kSoftGray)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.btnCancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lowercases and strips Latin accents so alphabetical sort places e.g.
/// "Árbol de Jade" next to "Arce..." rather than after "Zelkova" — plain
/// `String.compareTo` orders accented code points (U+00C0+) after 'z'.
const _diacriticsFold = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ñ': 'n', 'ç': 'c', 'ý': 'y', 'ÿ': 'y',
};

String _foldDiacritics(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_diacriticsFold[ch] ?? ch);
  }
  return buffer.toString();
}
