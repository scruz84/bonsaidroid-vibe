import 'package:flutter/widgets.dart';

/// Predefined bonsai species with their recommended monthly care calendars.
/// Months are 0-indexed (0 = January, ..., 11 = December).
class BonsaiSpecies {
  /// Stable machine key (e.g. `'arce_palmatum'`) used to look up localized
  /// names in [SpeciesRegistry.localizedNames] — independent of display text
  /// so matching survives a language switch.
  final String key;
  /// Spanish fallback/default display name. UI code should prefer
  /// [localizedCommonName] instead.
  final String commonName;
  final String scientificName;
  /// Map of [WorkTaskType.key] to a set of recommended months (0-11).
  final Map<String, Set<int>> recommendedMonths;

  const BonsaiSpecies({
    required this.key,
    required this.commonName,
    required this.scientificName,
    required this.recommendedMonths,
  });

  /// Locale-aware common name, falling back to the Spanish [commonName] if
  /// no translation is registered for the active locale.
  String localizedCommonName(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return SpeciesRegistry.localizedNames[key]?[code] ?? commonName;
  }
}

class SpeciesRegistry {
  SpeciesRegistry._();

  static const _allYear = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
  // Mar, Apr, May, Jun, Sep, Oct, Nov
  static const _springAutumnFert = {2, 3, 4, 5, 8, 9, 10};
  // Jan, Feb, Nov, Dec
  static const _deciduousPruning = {0, 1, 10, 11};
  // Apr, May, Jun, Jul
  static const _deciduousPinching = {3, 4, 5, 6};
  // Oct, Nov, Dec, Jan, Feb
  static const _deciduousWiring = {9, 10, 11, 0, 1};
  static const _deciduousDefoliation = {5, 6};
  static const _deciduousRepotting = {1, 2};

  static const _coniferPruning = {1, 2, 9, 10};
  static const _coniferPinching = {3, 4, 5, 6, 7};
  static const _coniferWiring = {10, 11, 0, 1};
  static const _coniferRepotting = {2, 3, 8};

  static const _medPruning = {1, 2};
  static const _medPinching = {3, 4, 5, 6, 7};
  static const _medWiring = {2, 3, 4, 5, 6};
  static const _medRepotting = {3, 4};

  static const _tropicalPruning = {2, 3, 4, 5, 6, 7};
  static const _tropicalPinching = {2, 3, 4, 5, 6, 7, 8, 9};
  static const _tropicalWiring = {2, 3, 4, 5, 6, 7};
  static const _tropicalRepotting = {4, 5, 6};

  static BonsaiSpecies _deciduous(String key, String common, String scientific) {
    return BonsaiSpecies(
      key: key,
      commonName: common,
      scientificName: scientific,
      recommendedMonths: {
        'WATERING': _allYear,
        'FERTILIZING': _springAutumnFert,
        'PRUNING': _deciduousPruning,
        'PINCHING': _deciduousPinching,
        'WIRING': _deciduousWiring,
        'DEFOLIATION': _deciduousDefoliation,
        'REPOTTING': _deciduousRepotting,
        'SPRAYING': {2, 3, 10, 11},
        'CLEANING': _allYear,
        'WOODWORK': {10, 11, 0, 1},
      },
    );
  }

  static BonsaiSpecies _conifer(String key, String common, String scientific) {
    return BonsaiSpecies(
      key: key,
      commonName: common,
      scientificName: scientific,
      recommendedMonths: {
        'WATERING': _allYear,
        'FERTILIZING': _springAutumnFert,
        'PRUNING': _coniferPruning,
        'PINCHING': _coniferPinching,
        'WIRING': _coniferWiring,
        'DEFOLIATION': const {},
        'REPOTTING': _coniferRepotting,
        'SPRAYING': {3, 4, 9, 10},
        'CLEANING': _allYear,
        'WOODWORK': _allYear,
      },
    );
  }

  static BonsaiSpecies _mediterranean(String key, String common, String scientific) {
    return BonsaiSpecies(
      key: key,
      commonName: common,
      scientificName: scientific,
      recommendedMonths: {
        'WATERING': _allYear,
        'FERTILIZING': _springAutumnFert,
        'PRUNING': _medPruning,
        'PINCHING': _medPinching,
        'WIRING': _medWiring,
        'DEFOLIATION': {5, 6},
        'REPOTTING': _medRepotting,
        'SPRAYING': {2, 3, 8, 9},
        'CLEANING': _allYear,
        'WOODWORK': {4, 5, 6, 7},
      },
    );
  }

  static BonsaiSpecies _tropical(String key, String common, String scientific) {
    return BonsaiSpecies(
      key: key,
      commonName: common,
      scientificName: scientific,
      recommendedMonths: {
        'WATERING': _allYear,
        'FERTILIZING': {1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
        'PRUNING': _tropicalPruning,
        'PINCHING': _tropicalPinching,
        'WIRING': _tropicalWiring,
        'DEFOLIATION': {5, 6},
        'REPOTTING': _tropicalRepotting,
        'SPRAYING': {3, 4, 5, 6, 7, 8},
        'CLEANING': _allYear,
        'WOODWORK': const {},
      },
    );
  }

  static final List<BonsaiSpecies> speciesList = <BonsaiSpecies>[
    // Deciduous
    _deciduous('arce_palmatum', 'Arce Palmatum', 'Acer palmatum'),
    _deciduous('olmo_chino', 'Olmo Chino', 'Ulmus parvifolia'),
    _deciduous('ginkgo_biloba', 'Ginkgo Biloba', 'Ginkgo biloba'),
    _deciduous('manzano_silvestre', 'Manzano Silvestre', 'Malus halliana'),
    _deciduous('cotoneaster', 'Cotoneaster', 'Cotoneaster horizontalis'),
    _deciduous('wisteria', 'Wisteria / Glicinia', 'Wisteria sinensis'),
    _deciduous('higuera', 'Higuera', 'Ficus carica'),
    _deciduous('membrillero', 'Membrillero de Japón', 'Chaenomeles speciosa'),
    _deciduous('granado_enano', 'Granado Enano', "Punica granatum 'Nana'"),
    _deciduous('almez', 'Almez', 'Celtis australis'),
    _deciduous('carpe_japones', 'Carpe Japonés', 'Carpinus loose-flowered'),
    _deciduous('haya_japonesa', 'Haya Japonesa', 'Fagus crenata'),
    _deciduous('espino_albar', 'Espino Albar', 'Crataegus monogyna'),
    _deciduous('cerezo_flor', 'Cerezo de Flor / Sakura', 'Prunus serrulata'),
    _deciduous('larix', 'Larix / Alerce', 'Larix decidua'),
    // Conifers
    _conifer('pino_negro', 'Pino Negro Japonés', 'Pinus thunbergii'),
    _conifer('pino_silvestre', 'Pino Silvestre', 'Pinus sylvestris'),
    _conifer('pino_blanco', 'Pino Blanco Japonés', 'Pinus parviflora'),
    _conifer('junipero_shimpaku', "Junípero Shimpaku", "Juniperus chinensis 'Shimpaku'"),
    _conifer('junipero_san_jose', 'Junípero San José', 'Juniperus californica'),
    _conifer('tejo', 'Tejo Común', 'Taxus baccata'),
    _conifer('cipres_pantanos', 'Ciprés de los Pantanos', 'Taxodium distichum'),
    _conifer('cipres_lawson', 'Ciprés de Lawson', 'Chamaecyparis lawsoniana'),
    _conifer('abeto_rojo', 'Abeto Rojo', 'Picea abies'),
    // Mediterranean
    _mediterranean('olivo', 'Olivo', 'Olea europaea'),
    _mediterranean('encina', 'Encina', 'Quercus ilex'),
    _mediterranean('alcornoque', 'Alcornoque', 'Quercus suber'),
    _mediterranean('acebuche', 'Acebuche / Olivo Silvestre', 'Olea europaea var. sylvestris'),
    _mediterranean('pino_carrasco', 'Pino Carrasco', 'Pinus halepensis'),
    // Tropical / Indoor
    _tropical('ficus_retusa', 'Ficus Retusa', 'Ficus microcarpa'),
    _tropical('carmona', 'Carmona / Té de Fukien', 'Carmona microphylla'),
    _tropical('serissa', 'Serissa / Árbol de las mil estrellas', 'Serissa foetida'),
    _tropical('buganvilla', 'Buganvilla', 'Bougainvillea glabra'),
    _tropical('portulacaria', 'Portulacaria Afra / Árbol de la abundancia', 'Portulacaria afra'),
    _tropical('podocarpo', 'Podocarpo / Pino Budista', 'Podocarpus macrophyllus'),
    _tropical('jacaranda', 'Jacaranda', 'Jacaranda mimosifolia'),
  ]..sort((a, b) => a.commonName.compareTo(b.commonName));

  /// Common-name translations per species [BonsaiSpecies.key], keyed by
  /// language code — mirrors the native Android app's per-locale
  /// `species_*` string resources. Used both for [BonsaiSpecies
  /// .localizedCommonName] and, in [find], to keep matching stored
  /// `Plant.type` text tolerant of whichever language it was picked in.
  static const Map<String, Map<String, String>> localizedNames = {
    'arce_palmatum': {'es': 'Arce Palmatum', 'en': 'Japanese Maple', 'fr': 'Érable du Japon', 'it': 'Acero palmato'},
    'olmo_chino': {'es': 'Olmo Chino', 'en': 'Chinese Elm', 'fr': 'Orme de Chine', 'it': 'Olmo cinese'},
    'ginkgo_biloba': {'es': 'Ginkgo Biloba', 'en': 'Ginkgo Biloba', 'fr': 'Ginkgo biloba', 'it': 'Ginkgo biloba'},
    'manzano_silvestre': {'es': 'Manzano Silvestre', 'en': 'Crabapple', 'fr': 'Pommier sauvage', 'it': 'Melo selvatico'},
    'cotoneaster': {'es': 'Cotoneaster', 'en': 'Cotoneaster', 'fr': 'Cotonéaster', 'it': 'Cotoneaster'},
    'wisteria': {'es': 'Wisteria / Glicinia', 'en': 'Wisteria', 'fr': 'Glycine', 'it': 'Glicine'},
    'higuera': {'es': 'Higuera', 'en': 'Fig Tree', 'fr': 'Figuier', 'it': 'Fico'},
    'membrillero': {'es': 'Membrillero de Japón', 'en': 'Japanese Quince', 'fr': 'Cognassier du Japon', 'it': 'Cotogno del Giappone'},
    'granado_enano': {'es': 'Granado Enano', 'en': 'Dwarf Pomegranate', 'fr': 'Grenadier nain', 'it': 'Melograno nano'},
    'almez': {'es': 'Almez', 'en': 'European Nettle Tree', 'fr': 'Micocoulier de Provence', 'it': 'Bagolaro'},
    'carpe_japones': {'es': 'Carpe Japonés', 'en': 'Japanese Hornbeam', 'fr': 'Charme du Japon', 'it': 'Carpino giapponese'},
    'haya_japonesa': {'es': 'Haya Japonesa', 'en': 'Japanese Beech', 'fr': 'Hêtre du Japon', 'it': 'Faggio giapponese'},
    'espino_albar': {'es': 'Espino Albar', 'en': 'Hawthorn', 'fr': 'Aubépine', 'it': 'Biancospino'},
    'cerezo_flor': {'es': 'Cerezo de Flor / Sakura', 'en': 'Flowering Cherry / Sakura', 'fr': 'Cerisier à fleurs / Sakura', 'it': 'Ciliegio da fiore / Sakura'},
    'larix': {'es': 'Larix / Alerce', 'en': 'Larch', 'fr': 'Mélèze', 'it': 'Larice'},
    'pino_negro': {'es': 'Pino Negro Japonés', 'en': 'Japanese Black Pine', 'fr': 'Pin noir du Japon', 'it': 'Pino nero giapponese'},
    'pino_silvestre': {'es': 'Pino Silvestre', 'en': 'Scots Pine', 'fr': 'Pin sylvestre', 'it': 'Pino silvestre'},
    'pino_blanco': {'es': 'Pino Blanco Japonés', 'en': 'Japanese White Pine', 'fr': 'Pin blanc du Japon', 'it': 'Pino bianco giapponese'},
    'junipero_shimpaku': {'es': 'Junípero Shimpaku', 'en': 'Shimpaku Juniper', 'fr': 'Genévrier Shimpaku', 'it': 'Ginepro Shimpaku'},
    'junipero_san_jose': {'es': 'Junípero San José', 'en': 'California Juniper', 'fr': 'Genévrier de Californie', 'it': 'Ginepro della California'},
    'tejo': {'es': 'Tejo Común', 'en': 'Common Yew', 'fr': 'If commun', 'it': 'Tasso comune'},
    'cipres_pantanos': {'es': 'Ciprés de los Pantanos', 'en': 'Bald Cypress', 'fr': 'Cyprès chauve', 'it': 'Cipresso calvo'},
    'cipres_lawson': {'es': 'Ciprés de Lawson', 'en': 'Lawson Cypress', 'fr': 'Cyprès de Lawson', 'it': 'Cipresso di Lawson'},
    'abeto_rojo': {'es': 'Abeto Rojo', 'en': 'Norway Spruce', 'fr': 'Épicéa commun', 'it': 'Abete rosso'},
    'olivo': {'es': 'Olivo', 'en': 'Olive Tree', 'fr': 'Olivier', 'it': 'Olivo'},
    'encina': {'es': 'Encina', 'en': 'Holm Oak', 'fr': 'Chêne vert', 'it': 'Leccio'},
    'alcornoque': {'es': 'Alcornoque', 'en': 'Cork Oak', 'fr': 'Chêne-liège', 'it': 'Sughera'},
    'acebuche': {'es': 'Acebuche / Olivo Silvestre', 'en': 'Wild Olive', 'fr': 'Oléastre / Olivier sauvage', 'it': 'Olivastro / Olivo selvatico'},
    'pino_carrasco': {'es': 'Pino Carrasco', 'en': 'Aleppo Pine', 'fr': "Pin d'Alep", 'it': "Pino d'Aleppo"},
    'ficus_retusa': {'es': 'Ficus Retusa', 'en': 'Ficus Retusa', 'fr': 'Ficus Retusa', 'it': 'Ficus Retusa'},
    'carmona': {'es': 'Carmona / Té de Fukien', 'en': 'Fukien Tea', 'fr': 'Carmona / Thé de Fukien', 'it': 'Carmona / Tè di Fukien'},
    'serissa': {'es': 'Serissa / Árbol de las mil estrellas', 'en': 'Snowrose / Serissa', 'fr': 'Serissa / Arbre aux mille étoiles', 'it': 'Serissa / Albero delle mille stelle'},
    'buganvilla': {'es': 'Buganvilla', 'en': 'Bougainvillea', 'fr': 'Bougainvillier', 'it': 'Buganvillea'},
    'portulacaria': {'es': 'Portulacaria Afra / Árbol de la abundancia', 'en': 'Dwarf Jade', 'fr': 'Pourpier en arbre / Portulacaria', 'it': 'Portulacaria afra / Albero di giada'},
    'podocarpo': {'es': 'Podocarpo / Pino Budista', 'en': 'Buddhist Pine', 'fr': 'Podocarpus / Pin bouddhiste', 'it': 'Pino buddista'},
    'jacaranda': {'es': 'Jacaranda', 'en': 'Jacaranda', 'fr': 'Jacaranda', 'it': 'Jacaranda'},
  };

  /// Finds a species matching its stable [BonsaiSpecies.key], its scientific
  /// name, or a common name in ANY of the app's 4 supported languages
  /// (case-insensitively). The key match covers newly-created plants (see
  /// [PlantFormDialog], which now stores `Plant.type` as this stable key
  /// rather than display text); the name matches are kept for backward
  /// compatibility with plants saved before that change — mirrors
  /// [WorkTaskType.fromString]'s multilingual tolerance for the same reason.
  static BonsaiSpecies? find(String type) {
    if (type.isEmpty) return null;
    final lower = type.toLowerCase();
    for (final s in speciesList) {
      if (s.key == lower) return s;
      if (s.scientificName.toLowerCase() == lower) return s;
      final names = localizedNames[s.key];
      if (names != null) {
        if (names.values.any((name) => name.toLowerCase() == lower)) return s;
      } else if (s.commonName.toLowerCase() == lower) {
        return s;
      }
    }
    return null;
  }

  /// Resolves a stored `Plant.type` string to display text: the localized
  /// common name if it matches a known species (by key or by legacy
  /// free-text name), or the raw stored text unchanged otherwise (a custom,
  /// non-catalog species/variety the user typed by hand).
  static String displayName(String type, BuildContext context) {
    if (type.isEmpty) return type;
    return find(type)?.localizedCommonName(context) ?? type;
  }
}
