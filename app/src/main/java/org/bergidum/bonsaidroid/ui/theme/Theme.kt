package org.bergidum.bonsaidroid.ui.theme

import android.os.Build
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext

private val DarkColorScheme =
  darkColorScheme(
    primary = DarkMonochromeGreen,
    secondary = PolishSecondary,
    tertiary = PolishSecondary,
    background = DarkBackground,
    surface = DarkSurface,
    surfaceVariant = DarkCardBg,
    outline = DarkBorder,
    onPrimary = Color(0xFF0F2410),
    onSecondary = Color(0xFF0F2410),
    onBackground = DarkTextPrimary,
    onSurface = DarkTextPrimary,
    primaryContainer = Color(0xFF1E3A20),
    onPrimaryContainer = Color(0xFFC8E6C9)
  )

private val LightColorScheme =
  lightColorScheme(
    primary = PolishPrimary,
    secondary = PolishSecondary,
    tertiary = PolishTerracotta,
    background = LightBackground,
    surface = LightSurface,
    surfaceVariant = LightCardBg,
    outline = LightBorder,
    onPrimary = LightSurface,
    onSecondary = LightSurface,
    onBackground = LightTextPrimary,
    onSurface = LightTextPrimary,
    primaryContainer = PolishAccent,
    onPrimaryContainer = PolishOnAccent
  )

enum class ThemeMode {
  SYSTEM, LIGHT, DARK
}

@Composable
fun MyApplicationTheme(
  themeMode: ThemeMode = ThemeMode.SYSTEM,
  dynamicColor: Boolean = false, // Set to false to prioritize our organic theme
  content: @Composable () -> Unit,
) {
  val darkTheme = when (themeMode) {
    ThemeMode.LIGHT -> false
    ThemeMode.DARK -> true
    ThemeMode.SYSTEM -> isSystemInDarkTheme()
  }

  val colorScheme =
    when {
      dynamicColor && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
        val context = LocalContext.current
        if (darkTheme) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
      }

      darkTheme -> DarkColorScheme
      else -> LightColorScheme
    }

  MaterialTheme(colorScheme = colorScheme, typography = Typography, content = content)
}
