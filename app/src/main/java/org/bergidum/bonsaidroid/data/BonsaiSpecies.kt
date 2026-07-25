package org.bergidum.bonsaidroid.data

import org.bergidum.bonsaidroid.R

data class BonsaiSpecies(
    val commonName: String,
    val nameRes: Int,
    val scientificName: String,
    val recommendedMonths: Map<String, Set<Int>> // Map of WorkTaskType.key to set of months (0 = Jan, ..., 11 = Dec)
)

object BonsaiSpeciesRegistry {
    // Standard sets of months for task recommendations (0 = January, ..., 11 = December)
    private val ALL_YEAR = (0..11).toSet()
    private val SPRING_AUTUMN_FERT = setOf(2, 3, 4, 5, 8, 9, 10) // Mar, Apr, May, Jun, Sep, Oct, Nov
    private val DECIDUOUS_PRUNING = setOf(0, 1, 10, 11) // Jan, Feb, Nov, Dec
    private val DECIDUOUS_PINCHING = setOf(3, 4, 5, 6) // Apr, May, Jun, Jul
    private val DECIDUOUS_WIRING = setOf(9, 10, 11, 0, 1) // Oct, Nov, Dec, Jan, Feb
    private val DECIDUOUS_DEFOLIATION = setOf(5, 6) // Jun, Jul
    private val DECIDUOUS_REPOTTING = setOf(1, 2) // Feb, Mar

    private val CONIFER_PRUNING = setOf(1, 2, 9, 10) // Feb, Mar, Oct, Nov
    private val CONIFER_PINCHING = setOf(3, 4, 5, 6, 7) // Apr, May, Jun, Jul, Aug
    private val CONIFER_WIRING = setOf(10, 11, 0, 1) // Nov, Dec, Jan, Feb
    private val CONIFER_REPOTTING = setOf(2, 3, 8) // Mar, Apr, Sep

    private val MEDITERRANEAN_PRUNING = setOf(1, 2) // Feb, Mar
    private val MEDITERRANEAN_PINCHING = setOf(3, 4, 5, 6, 7) // Apr, May, Jun, Jul, Aug
    private val MEDITERRANEAN_WIRING = setOf(2, 3, 4, 5, 6) // Mar, Apr, May, Jun, Jul
    private val MEDITERRANEAN_REPOTTING = setOf(3, 4) // Apr, May

    private val TROPICAL_PRUNING = setOf(2, 3, 4, 5, 6, 7) // Mar to Aug
    private val TROPICAL_PINCHING = setOf(2, 3, 4, 5, 6, 7, 8, 9) // Mar to Oct
    private val TROPICAL_WIRING = setOf(2, 3, 4, 5, 6, 7) // Mar to Aug
    private val TROPICAL_REPOTTING = setOf(4, 5, 6) // May, Jun, Jul

    // Deciduous Profile
    private fun deciduous(common: String, nameRes: Int, scientific: String) = BonsaiSpecies(
        commonName = common,
        nameRes = nameRes,
        scientificName = scientific,
        recommendedMonths = mapOf(
            "WATERING" to ALL_YEAR,
            "FERTILIZING" to SPRING_AUTUMN_FERT,
            "PRUNING" to DECIDUOUS_PRUNING,
            "PINCHING" to DECIDUOUS_PINCHING,
            "WIRING" to DECIDUOUS_WIRING,
            "DEFOLIATION" to DECIDUOUS_DEFOLIATION,
            "REPOTTING" to DECIDUOUS_REPOTTING,
            "SPRAYING" to setOf(2, 3, 10, 11), // Spring/Autumn preventative
            "CLEANING" to ALL_YEAR,
            "WOODWORK" to setOf(10, 11, 0, 1)
        )
    )

    // Conifer Profile
    private fun conifer(common: String, nameRes: Int, scientific: String) = BonsaiSpecies(
        commonName = common,
        nameRes = nameRes,
        scientificName = scientific,
        recommendedMonths = mapOf(
            "WATERING" to ALL_YEAR,
            "FERTILIZING" to SPRING_AUTUMN_FERT,
            "PRUNING" to CONIFER_PRUNING,
            "PINCHING" to CONIFER_PINCHING,
            "WIRING" to CONIFER_WIRING,
            "DEFOLIATION" to emptySet(),
            "REPOTTING" to CONIFER_REPOTTING,
            "SPRAYING" to setOf(3, 4, 9, 10),
            "CLEANING" to ALL_YEAR,
            "WOODWORK" to ALL_YEAR
        )
    )

    // Mediterranean Profile
    private fun mediterranean(common: String, nameRes: Int, scientific: String) = BonsaiSpecies(
        commonName = common,
        nameRes = nameRes,
        scientificName = scientific,
        recommendedMonths = mapOf(
            "WATERING" to ALL_YEAR,
            "FERTILIZING" to SPRING_AUTUMN_FERT,
            "PRUNING" to MEDITERRANEAN_PRUNING,
            "PINCHING" to MEDITERRANEAN_PINCHING,
            "WIRING" to MEDITERRANEAN_WIRING,
            "DEFOLIATION" to setOf(5, 6),
            "REPOTTING" to MEDITERRANEAN_REPOTTING,
            "SPRAYING" to setOf(2, 3, 8, 9),
            "CLEANING" to ALL_YEAR,
            "WOODWORK" to setOf(4, 5, 6, 7)
        )
    )

    // Tropical Profile
    private fun tropical(common: String, nameRes: Int, scientific: String) = BonsaiSpecies(
        commonName = common,
        nameRes = nameRes,
        scientificName = scientific,
        recommendedMonths = mapOf(
            "WATERING" to ALL_YEAR,
            "FERTILIZING" to (1..10).toSet(), // Most of the year except deep winter
            "PRUNING" to TROPICAL_PRUNING,
            "PINCHING" to TROPICAL_PINCHING,
            "WIRING" to TROPICAL_WIRING,
            "DEFOLIATION" to setOf(5, 6),
            "REPOTTING" to TROPICAL_REPOTTING,
            "SPRAYING" to setOf(3, 4, 5, 6, 7, 8),
            "CLEANING" to ALL_YEAR,
            "WOODWORK" to emptySet()
        )
    )

    val speciesList: List<BonsaiSpecies> = listOf(
        // Deciduous
        deciduous("Arce Palmatum", R.string.species_arce_palmatum, "Acer palmatum"),
        deciduous("Olmo Chino", R.string.species_olmo_chino, "Ulmus parvifolia"),
        deciduous("Ginkgo Biloba", R.string.species_ginkgo_biloba, "Ginkgo biloba"),
        deciduous("Manzano Silvestre", R.string.species_manzano_silvestre, "Malus halliana"),
        deciduous("Cotoneaster", R.string.species_cotoneaster, "Cotoneaster horizontalis"),
        deciduous("Wisteria / Glicinia", R.string.species_wisteria, "Wisteria sinensis"),
        deciduous("Higuera", R.string.species_higuera, "Ficus carica"),
        deciduous("Membrillero de Japón", R.string.species_membrillero, "Chaenomeles speciosa"),
        deciduous("Granado Enano", R.string.species_granado_enano, "Punica granatum 'Nana'"),
        deciduous("Almez", R.string.species_almez, "Celtis australis"),
        deciduous("Carpe Japonés", R.string.species_carpe_japones, "Carpinus loose-flowered"),
        deciduous("Haya Japonesa", R.string.species_haya_japonesa, "Fagus crenata"),
        deciduous("Espino Albar", R.string.species_espino_albar, "Crataegus monogyna"),
        deciduous("Cerezo de Flor / Sakura", R.string.species_cerezo_flor, "Prunus serrulata"),
        deciduous("Larix / Alerce", R.string.species_larix, "Larix decidua"),

        // Conifers
        conifer("Pino Negro Japonés", R.string.species_pino_negro, "Pinus thunbergii"),
        conifer("Pino Silvestre", R.string.species_pino_silvestre, "Pinus sylvestris"),
        conifer("Pino Blanco Japonés", R.string.species_pino_blanco, "Pinus parviflora"),
        conifer("Junípero Shimpaku", R.string.species_junipero_shimpaku, "Juniperus chinensis 'Shimpaku'"),
        conifer("Junípero San José", R.string.species_junipero_san_jose, "Juniperus californica"),
        conifer("Tejo Común", R.string.species_tejo, "Taxus baccata"),
        conifer("Ciprés de los Pantanos", R.string.species_cipres_pantanos, "Taxodium distichum"),
        conifer("Ciprés de Lawson", R.string.species_cipres_lawson, "Chamaecyparis lawsoniana"),
        conifer("Abeto Rojo", R.string.species_abeto_rojo, "Picea abies"),

        // Mediterranean
        mediterranean("Olivo", R.string.species_olivo, "Olea europaea"),
        mediterranean("Encina", R.string.species_encina, "Quercus ilex"),
        mediterranean("Alcornoque", R.string.species_alcornoque, "Quercus suber"),
        mediterranean("Acebuche / Olivo Silvestre", R.string.species_acebuche, "Olea europaea var. sylvestris"),
        mediterranean("Pino Carrasco", R.string.species_pino_carrasco, "Pinus halepensis"),

        // Tropical / Indoor
        tropical("Ficus Retusa", R.string.species_ficus_retusa, "Ficus microcarpa"),
        tropical("Carmona / Té de Fukien", R.string.species_carmona, "Carmona microphylla"),
        tropical("Serissa / Árbol de las mil estrellas", R.string.species_serissa, "Serissa foetida"),
        tropical("Buganvilla", R.string.species_buganvilla, "Bougainvillea glabra"),
        tropical("Portulacaria Afra / Árbol de la abundancia", R.string.species_portulacaria, "Portulacaria afra"),
        tropical("Podocarpo / Pino Budista", R.string.species_podocarpo, "Podocarpus macrophyllus"),
        tropical("Jacaranda", R.string.species_jacaranda, "Jacaranda mimosifolia")
    ).sortedBy { it.commonName }
}
