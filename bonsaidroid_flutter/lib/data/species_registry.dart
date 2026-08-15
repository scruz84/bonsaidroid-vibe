/// Predefined bonsai species with their recommended monthly care calendars.
/// Months are 0-indexed (0 = January, ..., 11 = December).
class BonsaiSpecies {
  final String commonName;
  final String scientificName;
  /// Map of [WorkTaskType.key] to a set of recommended months (0-11).
  final Map<String, Set<int>> recommendedMonths;

  const BonsaiSpecies({
    required this.commonName,
    required this.scientificName,
    required this.recommendedMonths,
  });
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

  static BonsaiSpecies _deciduous(String common, String scientific) {
    return BonsaiSpecies(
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

  static BonsaiSpecies _conifer(String common, String scientific) {
    return BonsaiSpecies(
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

  static BonsaiSpecies _mediterranean(String common, String scientific) {
    return BonsaiSpecies(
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

  static BonsaiSpecies _tropical(String common, String scientific) {
    return BonsaiSpecies(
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
    _deciduous('Arce Palmatum', 'Acer palmatum'),
    _deciduous('Olmo Chino', 'Ulmus parvifolia'),
    _deciduous('Ginkgo Biloba', 'Ginkgo biloba'),
    _deciduous('Manzano Silvestre', 'Malus halliana'),
    _deciduous('Cotoneaster', 'Cotoneaster horizontalis'),
    _deciduous('Wisteria / Glicinia', 'Wisteria sinensis'),
    _deciduous('Higuera', 'Ficus carica'),
    _deciduous('Membrillero de Japón', 'Chaenomeles speciosa'),
    _deciduous('Granado Enano', "Punica granatum 'Nana'"),
    _deciduous('Almez', 'Celtis australis'),
    _deciduous('Carpe Japonés', 'Carpinus loose-flowered'),
    _deciduous('Haya Japonesa', 'Fagus crenata'),
    _deciduous('Espino Albar', 'Crataegus monogyna'),
    _deciduous('Cerezo de Flor / Sakura', 'Prunus serrulata'),
    _deciduous('Larix / Alerce', 'Larix decidua'),
    // Conifers
    _conifer('Pino Negro Japonés', 'Pinus thunbergii'),
    _conifer('Pino Silvestre', 'Pinus sylvestris'),
    _conifer('Pino Blanco Japonés', 'Pinus parviflora'),
    _conifer("Junípero Shimpaku", "Juniperus chinensis 'Shimpaku'"),
    _conifer('Junípero San José', 'Juniperus californica'),
    _conifer('Tejo Común', 'Taxus baccata'),
    _conifer('Ciprés de los Pantanos', 'Taxodium distichum'),
    _conifer('Ciprés de Lawson', 'Chamaecyparis lawsoniana'),
    _conifer('Abeto Rojo', 'Picea abies'),
    // Mediterranean
    _mediterranean('Olivo', 'Olea europaea'),
    _mediterranean('Encina', 'Quercus ilex'),
    _mediterranean('Alcornoque', 'Quercus suber'),
    _mediterranean('Acebuche / Olivo Silvestre', 'Olea europaea var. sylvestris'),
    _mediterranean('Pino Carrasco', 'Pinus halepensis'),
    // Tropical / Indoor
    _tropical('Ficus Retusa', 'Ficus microcarpa'),
    _tropical('Carmona / Té de Fukien', 'Carmona microphylla'),
    _tropical('Serissa / Árbol de las mil estrellas', 'Serissa foetida'),
    _tropical('Buganvilla', 'Bougainvillea glabra'),
    _tropical('Portulacaria Afra / Árbol de la abundancia', 'Portulacaria afra'),
    _tropical('Podocarpo / Pino Budista', 'Podocarpus macrophyllus'),
    _tropical('Jacaranda', 'Jacaranda mimosifolia'),
  ]..sort((a, b) => a.commonName.compareTo(b.commonName));

  /// Finds a species matching either the common name or the scientific name,
  /// case-insensitively. Returns null when no match is found.
  static BonsaiSpecies? find(String type) {
    if (type.isEmpty) return null;
    for (final s in speciesList) {
      if (s.commonName.toLowerCase() == type.toLowerCase() ||
          s.scientificName.toLowerCase() == type.toLowerCase()) {
        return s;
      }
    }
    return null;
  }
}