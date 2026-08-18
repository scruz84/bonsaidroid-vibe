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

  /// Pines (unlike junipers) respond poorly to autumn root disturbance, so
  /// repotting is narrowed to spring-only; candle work ("mekiri"/pinching)
  /// happens once candles have extended, roughly May–Jul, narrower than the
  /// generic conifer window.
  static const _pineOverrides = {
    'REPOTTING': {2, 3},
    'PINCHING': {4, 5, 6},
  };

  /// Junipers are pinched with fingertips almost continuously through the
  /// growing season, later into autumn than the generic conifer default.
  static const _juniperOverrides = {
    'PINCHING': {3, 4, 5, 6, 7, 8},
  };

  /// Full-leaf defoliation is a technique for vigorous, small-leaved
  /// broadleaf deciduous trees (maple, elm...) to force ramification — it
  /// doesn't apply to needle conifers, succulents (leaves are the water
  /// store), or the narrow-leaved evergreens below, so it's cleared rather
  /// than inherited from a shared category default.
  static const _noDefoliation = {'DEFOLIATION': <int>{}};

  /// Succulents (thick, water-storing leaves/stems) have a shorter active
  /// growth window than woody tropicals, so feeding is narrowed to spring
  /// through early autumn rather than the generic tropical Feb–Nov range.
  static const _succulentFertilizing = {
    'FERTILIZING': {2, 3, 4, 5, 6, 7, 8},
  };

  /// Species specifically prized for how well they back-bud and recover
  /// from cutting — they're commonly shaped via repeated light "clip and
  /// grow" pruning through the whole growing season, on top of the usual
  /// dormant-season structural pass, rather than just once a year.
  static const _extendedGrowingSeasonPruning = {
    'PRUNING': {0, 1, 3, 4, 5, 6, 7, 10, 11},
  };

  /// Species that flower in spring on wood set the previous year — a
  /// winter-only prune (the generic deciduous default) risks cutting off
  /// that wood before it blooms, so a post-bloom pass is added alongside
  /// the usual dormant-season structural one.
  static const _postBloomPruning = {
    'PRUNING': {0, 1, 3, 4, 10, 11},
  };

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

  /// Satsuki azalea's calendar is hand-built rather than derived from one of
  /// the 4 categories above: it flowers on wood set the previous summer, so
  /// pruning and repotting both happen right after bloom — pruning in
  /// winter like a typical deciduous tree would simply cut off next year's
  /// flowers, and it doesn't fit the conifer/Mediterranean/tropical molds
  /// either.
  static BonsaiSpecies _azalea(String key, String common, String scientific) {
    return BonsaiSpecies(
      key: key,
      commonName: common,
      scientificName: scientific,
      recommendedMonths: {
        'WATERING': _allYear,
        'FERTILIZING': {2, 3, 6, 7, 8},
        'PRUNING': {5, 6},
        'PINCHING': {5, 6, 7},
        'WIRING': {6, 7, 8},
        'DEFOLIATION': const {},
        'REPOTTING': {5, 6},
        'SPRAYING': {2, 3, 8, 9},
        'CLEANING': _allYear,
        'WOODWORK': const {},
      },
    );
  }

  /// Returns [base] with select [BonsaiSpecies.recommendedMonths] task-type
  /// entries replaced — for species whose care genuinely deviates from their
  /// shared category default (see call sites below for the specific,
  /// species-level reasoning) without needing a whole bespoke calendar.
  static BonsaiSpecies _withOverrides(
      BonsaiSpecies base, Map<String, Set<int>> overrides) {
    return BonsaiSpecies(
      key: base.key,
      commonName: base.commonName,
      scientificName: base.scientificName,
      recommendedMonths: {...base.recommendedMonths, ...overrides},
    );
  }

  static final List<BonsaiSpecies> speciesList = <BonsaiSpecies>[
    // Deciduous
    _deciduous('arce_palmatum', 'Arce Palmatum', 'Acer palmatum'),
    // Prized for ramification via repeated "clip and grow" pruning through
    // the growing season, not just one winter structural pass.
    _withOverrides(
      _deciduous('arce_tridente', 'Arce Tridente', 'Acer buergerianum'),
      _extendedGrowingSeasonPruning,
    ),
    // One of the most pruning-tolerant bonsai species there is — commonly
    // clipped throughout the growing season, not just while dormant.
    _withOverrides(
      _deciduous('olmo_chino', 'Olmo Chino', 'Ulmus parvifolia'),
      _extendedGrowingSeasonPruning,
    ),
    // Grown almost exclusively in the fine-ramified "broom" (hokidachi)
    // style, which is maintained by repeated growing-season tip-pruning.
    _withOverrides(
      _deciduous('zelkova', 'Zelkova / Olmo Japonés', 'Zelkova serrata'),
      _extendedGrowingSeasonPruning,
    ),
    // Slower to back-bud and to recover from cuts than maple/elm, so the
    // single dormant-season structural prune (the generic deciduous
    // default) is the right amount of intervention as-is.
    _deciduous('ginkgo_biloba', 'Ginkgo Biloba', 'Ginkgo biloba'),
    // Flowers on old wood set the previous year — shape right after bloom
    // too, not just in winter, or next year's flowers get cut off.
    _withOverrides(
      _deciduous('manzano_silvestre', 'Manzano Silvestre', 'Malus halliana'),
      _postBloomPruning,
    ),
    // Grown for its spring flowers/autumn berries, set on old wood — same
    // post-bloom pruning caveat as crabapple/hawthorn.
    _withOverrides(
      _deciduous('cotoneaster', 'Cotoneaster', 'Cotoneaster horizontalis'),
      _postBloomPruning,
    ),
    // Vigorous vine: needs its long new shoots cut back repeatedly through
    // spring–summer (not just one dormant-season structural pass) to keep
    // it in bonsai scale.
    _withOverrides(
      _deciduous('wisteria', 'Wisteria / Glicinia', 'Wisteria sinensis'),
      _extendedGrowingSeasonPruning,
    ),
    // Exceptionally vigorous and fast-recovering even by fig standards —
    // tolerates growing-season clip-and-grow pruning and a later, longer
    // defoliation window than most deciduous species.
    _withOverrides(
      _deciduous('higuera', 'Higuera', 'Ficus carica'),
      {..._extendedGrowingSeasonPruning, 'DEFOLIATION': {5, 6, 7}},
    ),
    // Blooms in late winter/early spring on old wood — same post-bloom
    // pruning caveat as crabapple/hawthorn.
    _withOverrides(
      _deciduous('membrillero', 'Membrillero de Japón', 'Chaenomeles speciosa'),
      _postBloomPruning,
    ),
    // Blooms on new growth, so winter structural pruning doesn't cost next
    // year's flowers — generic deciduous default is correct as-is.
    _deciduous('granado_enano', 'Granado Enano', "Punica granatum 'Nana'"),
    _deciduous('almez', 'Almez', 'Celtis australis'),
    // Prized for fine ramification via repeated growing-season pruning,
    // alongside elm/zelkova. Scientific name was previously the untranslated
    // English common name ("loose-flowered hornbeam") instead of the actual
    // binomial.
    _withOverrides(
      _deciduous('carpe_japones', 'Carpe Japonés', 'Carpinus laxiflora'),
      _extendedGrowingSeasonPruning,
    ),
    // Slow to back-bud; winter pruning cuts risk dieback back to the next
    // node since sap isn't flowing to seal/heal them. Commonly pruned in
    // late summer instead, once the year's extension growth has hardened.
    _withOverrides(
      _deciduous('haya_japonesa', 'Haya Japonesa', 'Fagus crenata'),
      {'PRUNING': {7, 8}},
    ),
    // Blooms in spring on old wood — same post-bloom pruning caveat.
    _withOverrides(
      _deciduous('espino_albar', 'Espino Albar', 'Crataegus monogyna'),
      _postBloomPruning,
    ),
    // Prunus is notoriously prone to dieback/disease from winter wounds and
    // sets its flower buds on old wood — shape right after flowering
    // instead of the usual dormant-season structural prune.
    _withOverrides(
      _deciduous('cerezo_flor', 'Cerezo de Flor / Sakura', 'Prunus serrulata'),
      {'PRUNING': {3, 4}},
    ),
    // A needle-bearing conifer that happens to be deciduous, not a broadleaf
    // tree — full-leaf "defoliation" doesn't apply to it.
    _withOverrides(
      _deciduous('larix', 'Larix / Alerce', 'Larix decidua'),
      _noDefoliation,
    ),
    // Conifers
    _withOverrides(_conifer('pino_negro', 'Pino Negro Japonés', 'Pinus thunbergii'), _pineOverrides),
    _withOverrides(_conifer('pino_silvestre', 'Pino Silvestre', 'Pinus sylvestris'), _pineOverrides),
    _withOverrides(_conifer('pino_blanco', 'Pino Blanco Japonés', 'Pinus parviflora'), _pineOverrides),
    _withOverrides(
      _conifer('junipero_shimpaku', "Junípero Shimpaku", "Juniperus chinensis 'Shimpaku'"),
      _juniperOverrides,
    ),
    _withOverrides(
      _conifer('junipero_san_jose', 'Junípero San José', 'Juniperus californica'),
      _juniperOverrides,
    ),
    _withOverrides(
      _conifer('junipero_procumbens', 'Junípero Procumbens', "Juniperus procumbens 'Nana'"),
      _juniperOverrides,
    ),
    _conifer('tejo', 'Tejo Común', 'Taxus baccata'),
    _conifer('cipres_pantanos', 'Ciprés de los Pantanos', 'Taxodium distichum'),
    _conifer('cipres_lawson', 'Ciprés de Lawson', 'Chamaecyparis lawsoniana'),
    // New candles are shortened/cut once extended but before needles
    // harden — a narrower window than the generic conifer default.
    _withOverrides(
      _conifer('abeto_rojo', 'Abeto Rojo', 'Picea abies'),
      {'PINCHING': {4, 5}},
    ),
    _conifer('criptomeria', 'Criptomeria / Cedro Japonés', 'Cryptomeria japonica'),
    // Mediterranean
    // Full defoliation isn't a standard technique for broadleaf evergreens —
    // it's associated with vigorous, small-leaved deciduous trees.
    _withOverrides(_mediterranean('olivo', 'Olivo', 'Olea europaea'), _noDefoliation),
    _withOverrides(_mediterranean('encina', 'Encina', 'Quercus ilex'), _noDefoliation),
    _withOverrides(_mediterranean('alcornoque', 'Alcornoque', 'Quercus suber'), _noDefoliation),
    _withOverrides(
      _mediterranean('acebuche', 'Acebuche / Olivo Silvestre', 'Olea europaea var. sylvestris'),
      _noDefoliation,
    ),
    // Actually a pine (Pinus halepensis), not a broadleaf evergreen — was
    // previously built via _mediterranean, which wrongly recommended
    // olive-grove-style pruning and broadleaf-only defoliation for it.
    _withOverrides(_conifer('pino_carrasco', 'Pino Carrasco', 'Pinus halepensis'), _pineOverrides),
    _withOverrides(_mediterranean('boj', 'Boj', 'Buxus sempervirens'), _noDefoliation),
    // One of the most vigorous, cut-tolerant bonsai shrubs — commonly
    // trimmed through almost the entire growing season, not just twice.
    _withOverrides(
      _mediterranean('aligustre', 'Aligustre', 'Ligustrum sinense'),
      _extendedGrowingSeasonPruning,
    ),
    // Tropical / Indoor
    // One of the fastest-recovering bonsai species there is — commonly
    // defoliated more than once across a longer window than most tropicals.
    _withOverrides(
      _tropical('ficus_retusa', 'Ficus Retusa', 'Ficus microcarpa'),
      {'DEFOLIATION': {4, 5, 6, 7, 8}},
    ),
    _tropical('carmona', 'Carmona / Té de Fukien', 'Carmona microphylla'),
    _tropical('serissa', 'Serissa / Árbol de las mil estrellas', 'Serissa foetida'),
    _tropical('buganvilla', 'Buganvilla', 'Bougainvillea glabra'),
    // Succulent (Crassula relative): don't strip its water-storing leaves,
    // and its active growth window is shorter than a woody tropical's.
    _withOverrides(
      _tropical('portulacaria', 'Portulacaria Afra / Árbol de la abundancia', 'Portulacaria afra'),
      {..._noDefoliation, ..._succulentFertilizing},
    ),
    // Narrow, needle-like evergreen foliage — not a defoliation candidate
    // despite the common "pine" name.
    _withOverrides(
      _tropical('podocarpo', 'Podocarpo / Pino Budista', 'Podocarpus macrophyllus'),
      _noDefoliation,
    ),
    _tropical('jacaranda', 'Jacaranda', 'Jacaranda mimosifolia'),
    _tropical('schefflera', 'Schefflera / Árbol Sombrilla', 'Schefflera arboricola'),
    // True jade (Crassula ovata) — a different, frost-tender succulent from
    // Portulacaria afra ("dwarf jade"), already covered above.
    _withOverrides(
      _tropical('arbol_jade', 'Árbol de Jade', 'Crassula ovata'),
      {..._noDefoliation, ..._succulentFertilizing},
    ),
    // Flowering / acid-loving — see _azalea's own doc comment.
    _azalea('azalea_satsuki', 'Azalea Satsuki', 'Rhododendron indicum'),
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
    'arce_tridente': {'es': 'Arce Tridente', 'en': 'Trident Maple', 'fr': 'Érable trident', 'it': 'Acero tridente'},
    'zelkova': {'es': 'Zelkova / Olmo Japonés', 'en': 'Japanese Zelkova', 'fr': 'Zelkova du Japon', 'it': 'Zelkova giapponese'},
    'junipero_procumbens': {'es': 'Junípero Procumbens', 'en': 'Procumbens Juniper', 'fr': 'Genévrier procumbens', 'it': 'Ginepro procumbens'},
    'criptomeria': {'es': 'Criptomeria / Cedro Japonés', 'en': 'Japanese Cedar', 'fr': 'Cryptomère du Japon', 'it': 'Criptomeria giapponese'},
    'boj': {'es': 'Boj', 'en': 'Boxwood', 'fr': 'Buis', 'it': 'Bosso'},
    'aligustre': {'es': 'Aligustre', 'en': 'Privet', 'fr': 'Troène', 'it': 'Ligustro'},
    'schefflera': {'es': 'Schefflera / Árbol Sombrilla', 'en': 'Umbrella Tree', 'fr': 'Arbre ombrelle', 'it': 'Albero ombrello'},
    'arbol_jade': {'es': 'Árbol de Jade', 'en': 'Jade Plant', 'fr': 'Arbre de Jade', 'it': 'Albero di Giada'},
    'azalea_satsuki': {'es': 'Azalea Satsuki', 'en': 'Satsuki Azalea', 'fr': 'Azalée Satsuki', 'it': 'Azalea Satsuki'},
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
