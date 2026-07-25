package org.bergidum.bonsaidroid.data

import android.content.Context
import android.content.res.Configuration
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Air
import androidx.compose.material.icons.filled.Assignment
import androidx.compose.material.icons.filled.Brush
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.ContentCut
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.LocalFlorist
import androidx.compose.material.icons.filled.Park
import androidx.compose.material.icons.filled.Science
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.filled.Yard
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import org.bergidum.bonsaidroid.R
import org.bergidum.bonsaidroid.ui.AppLanguage
import org.bergidum.bonsaidroid.ui.theme.PolishPrimary
import java.util.Locale

enum class WorkTaskType(
    val key: String,
    val titleRes: Int,
    val emoji: String,
    val icon: ImageVector
) {
    WATERING("WATERING", R.string.task_type_watering, "💧", Icons.Default.WaterDrop),
    FERTILIZING("FERTILIZING", R.string.task_type_fertilizing, "🧪", Icons.Default.Science),
    PRUNING("PRUNING", R.string.task_type_pruning, "✂️", Icons.Default.ContentCut),
    PINCHING("PINCHING", R.string.task_type_pinching, "🤏", Icons.Default.LocalFlorist),
    WIRING("WIRING", R.string.task_type_wiring, "➰", Icons.Default.Build),
    DEFOLIATION("DEFOLIATION", R.string.task_type_defoliation, "🍃", Icons.Default.Eco),
    REPOTTING("REPOTTING", R.string.task_type_repotting, "🪴", Icons.Default.Yard),
    CLEANING("CLEANING", R.string.task_type_cleaning, "🧼", Icons.Default.Brush),
    WOODWORK("WOODWORK", R.string.task_type_woodwork, "🪵", Icons.Default.Park),
    SPRAYING("SPRAYING", R.string.task_type_spraying, "💨", Icons.Default.Air),
    OTHER("OTHER", R.string.task_type_other, "📝", Icons.Default.Assignment);

    val color: Color
        @Composable
        get() = MaterialTheme.colorScheme.primary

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
