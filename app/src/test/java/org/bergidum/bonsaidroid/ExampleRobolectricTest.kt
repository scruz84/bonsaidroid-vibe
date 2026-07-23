package org.bergidum.bonsaidroid

import org.bergidum.bonsaidroid.R
import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [36], qualifiers = "es")
class ExampleRobolectricTest {

  @Test
  fun `read string from context`() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val appName = context.getString(R.string.app_name)
    assertEquals("Trabajos de Plantas", appName)
  }

  @Test
  fun `verify deletion confirmation string resources`() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    
    val deletePlantTitle = context.getString(R.string.dialog_delete_plant_title)
    assertEquals("¿Eliminar planta?", deletePlantTitle)

    val deletePlantMsg = context.getString(R.string.dialog_delete_plant_message, "Ficus")
    assertEquals("¿Estás seguro de que deseas eliminar la planta \"Ficus\"? Se borrarán permanentemente sus registros de trabajo y su historial de fotos.", deletePlantMsg)

    val deleteLogTitle = context.getString(R.string.dialog_delete_log_title)
    assertEquals("¿Eliminar trabajo?", deleteLogTitle)

    val deleteLogMsg = context.getString(R.string.dialog_delete_log_message, "Monstera")
    assertEquals("¿Estás seguro de que deseas eliminar este registro de trabajo de Monstera?", deleteLogMsg)

    val deletePhotoTitle = context.getString(R.string.dialog_delete_photo_title)
    assertEquals("¿Eliminar foto?", deletePhotoTitle)

    val clearConfirmTitle = context.getString(R.string.dialog_clear_confirm_title)
    assertEquals("¿Borrar todos los datos?", clearConfirmTitle)

    val btnDelete = context.getString(R.string.btn_delete)
    assertEquals("Eliminar", btnDelete)
  }

  @Test
  fun `verify theme string resources`() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    
    val themeSection = context.getString(R.string.settings_section_theme)
    assertEquals("Apariencia y Tema", themeSection)

    val themeTitle = context.getString(R.string.settings_theme_title)
    assertEquals("Tema de la aplicación", themeTitle)

    val optionLight = context.getString(R.string.theme_option_light)
    assertEquals("Claro", optionLight)

    val optionDark = context.getString(R.string.theme_option_dark)
    assertEquals("Oscuro", optionDark)

    val optionSystem = context.getString(R.string.theme_option_system)
    assertEquals("Sistema", optionSystem)
  }

  @Test
  fun `verify theme mode enum values`() {
    val modes = org.bergidum.bonsaidroid.ui.theme.ThemeMode.values()
    assertEquals(3, modes.size)
    assertEquals(org.bergidum.bonsaidroid.ui.theme.ThemeMode.SYSTEM, org.bergidum.bonsaidroid.ui.theme.ThemeMode.valueOf("SYSTEM"))
    assertEquals(org.bergidum.bonsaidroid.ui.theme.ThemeMode.LIGHT, org.bergidum.bonsaidroid.ui.theme.ThemeMode.valueOf("LIGHT"))
    assertEquals(org.bergidum.bonsaidroid.ui.theme.ThemeMode.DARK, org.bergidum.bonsaidroid.ui.theme.ThemeMode.valueOf("DARK"))
  }

  @Test
  fun `verify help progress string resources`() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    
    val helpTitle = context.getString(R.string.help_progress_percentage_title)
    assertEquals("¿Qué significa este porcentaje?", helpTitle)

    val helpDesc = context.getString(R.string.help_progress_percentage_desc)
    assert(helpDesc.contains("proporción de tareas de mantenimiento"))

    val btnUnderstood = context.getString(R.string.btn_understood)
    assertEquals("Entendido", btnUnderstood)
  }
}
