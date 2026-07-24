package org.bergidum.bonsaidroid.data

import android.content.Context
import android.content.res.Configuration
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import org.bergidum.bonsaidroid.R
import org.bergidum.bonsaidroid.ui.AppLanguage
import java.util.Locale

enum class WorkTaskType(
    val key: String,
    val titleRes: Int,
    val emoji: String,
    val color: Color
) {
    WATERING("WATERING", R.string.task_type_watering, "💧", Color(0xFF3A6931)),
    FERTILIZING("FERTILIZING", R.string.task_type_fertilizing, "🧪", Color(0xFFC85A32)),
    PRUNING("PRUNING", R.string.task_type_pruning, "✂️", Color(0xFFD97706)),
    PINCHING("PINCHING", R.string.task_type_pinching, "🤏", Color(0xFFEAB308)),
    WIRING("WIRING", R.string.task_type_wiring, "➰", Color(0xFF6366F1)),
    DEFOLIATION("DEFOLIATION", R.string.task_type_defoliation, "🍃", Color(0xFF10B981)),
    REPOTTING("REPOTTING", R.string.task_type_repotting, "🪴", Color(0xFF8B5A2B)),
    CLEANING("CLEANING", R.string.task_type_cleaning, "🧼", Color(0xFF06B6D4)),
    WOODWORK("WOODWORK", R.string.task_type_woodwork, "🪵", Color(0xFFA16207)),
    SPRAYING("SPRAYING", R.string.task_type_spraying, "💨", Color(0xFF8B5CF6)),
    OTHER("OTHER", R.string.task_type_other, "📝", Color(0xFF5E8C71));

    companion object {
        fun fromString(raw: String): WorkTaskType {
            val upper = raw.uppercase(Locale.ROOT)
            return when {
                upper.contains("WATER") || upper.contains("RIEGO") || upper.contains("ARROSAGE") || upper.contains("ANNAFFI") -> WATERING
                upper.contains("FERTILIZ") || upper.contains("ABONADO") || upper.contains("ENGRAIS") || upper.contains("CONCIM") -> FERTILIZING
                upper.contains("PRUN") || upper.contains("PODA") || upper.contains("TAILLE") || upper.contains("POTA") -> PRUNING
                upper.contains("PINCH") || upper.contains("PINZ") || upper.contains("PINCE") -> PINCHING
                upper.contains("WIR") || upper.contains("ALAMB") || upper.contains("LIGA") -> WIRING
                upper.contains("DEFOL") -> DEFOLIATION
                upper.contains("REPOT") || upper.contains("TRANSPL") || upper.contains("REMPOT") || upper.contains("RINVAS") -> REPOTTING
                upper.contains("CLEAN") || upper.contains("LIMP") || upper.contains("NETTOY") || upper.contains("PULIZ") -> CLEANING
                upper.contains("WOOD") || upper.contains("MADERA") || upper.contains("BOIS") || upper.contains("LEGNO") -> WOODWORK
                upper.contains("SPRAY") || upper.contains("FUMIG") || upper.contains("TRAITEMENT") || upper.contains("TRATTAM") -> SPRAYING
                else -> OTHER
            }
        }
    }
}

@Composable
fun WorkTaskType.getDisplayName(): String {
    return stringResource(id = titleRes)
}

@Composable
fun WorkTaskType.getDisplayNameWithEmoji(): String {
    return "${stringResource(id = titleRes)} $emoji"
}

fun WorkTaskType.getDisplayName(context: Context): String {
    return context.getString(titleRes)
}

fun WorkTaskType.getDisplayNameWithEmoji(context: Context): String {
    return "${context.getString(titleRes)} $emoji"
}

fun getLocalizedContext(context: Context, language: AppLanguage): Context {
    val locale = if (language.code.isEmpty()) {
        Locale.getDefault()
    } else {
        Locale(language.code)
    }
    Locale.setDefault(locale)
    val config = Configuration(context.resources.configuration)
    config.setLocale(locale)
    return context.createConfigurationContext(config)
}
