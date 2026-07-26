package org.bergidum.bonsaidroid

import org.bergidum.bonsaidroid.R
import org.bergidum.bonsaidroid.data.getDisplayName
import org.bergidum.bonsaidroid.data.getDisplayNameWithEmoji
import android.content.Context
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Park
import androidx.compose.ui.graphics.toArgb
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class ExampleRobolectricTest {

  private fun getSpanishContext(): Context {
    val base = ApplicationProvider.getApplicationContext<Context>()
    return org.bergidum.bonsaidroid.data.getLocalizedContext(base, org.bergidum.bonsaidroid.ui.AppLanguage.SPANISH)
  }

  @Test
  fun `read string from context`() {
    val context = getSpanishContext()
    val appName = context.getString(R.string.app_name)
    assertEquals("Trabajos de Plantas", appName)
  }

  @Test
  fun `verify work task type display names and emojis`() {
    val context = getSpanishContext()
    
    val watering = org.bergidum.bonsaidroid.data.WorkTaskType.WATERING
    assertEquals("Riego", watering.getDisplayName(context))
    assertEquals("Riego 💧", watering.getDisplayNameWithEmoji(context))

    val fertilizing = org.bergidum.bonsaidroid.data.WorkTaskType.FERTILIZING
    assertEquals("Abonado", fertilizing.getDisplayName(context))
    assertEquals("Abonado 🧪", fertilizing.getDisplayNameWithEmoji(context))

    val pruning = org.bergidum.bonsaidroid.data.WorkTaskType.PRUNING
    assertEquals("Poda", pruning.getDisplayName(context))
    assertEquals("Poda ✂️", pruning.getDisplayNameWithEmoji(context))

    val fromWateringString = org.bergidum.bonsaidroid.data.WorkTaskType.fromString("Riego 💧")
    assertEquals(org.bergidum.bonsaidroid.data.WorkTaskType.WATERING, fromWateringString)
  }

  @Test
  fun `verify deletion confirmation string resources`() {
    val context = getSpanishContext()
    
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
    val context = getSpanishContext()
    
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
  fun `verify monochrome theme colors`() {
    val polishPrimary = org.bergidum.bonsaidroid.ui.theme.PolishPrimary
    org.junit.Assert.assertEquals(0xFF3A6931.toInt(), polishPrimary.toArgb())

    val darkMonochromeGreen = org.bergidum.bonsaidroid.ui.theme.DarkMonochromeGreen
    org.junit.Assert.assertEquals(0xFF81C784.toInt(), darkMonochromeGreen.toArgb())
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
    val context = getSpanishContext()
    
    val helpTitle = context.getString(R.string.help_progress_percentage_title)
    assertEquals("¿Qué significa este porcentaje?", helpTitle)

    val helpDesc = context.getString(R.string.help_progress_percentage_desc)
    assert(helpDesc.contains("proporción de tareas de mantenimiento"))

    val btnUnderstood = context.getString(R.string.btn_understood)
    assertEquals("Entendido", btnUnderstood)
  }

  @Test
  fun `verify translations across languages`() {
    val context = ApplicationProvider.getApplicationContext<Context>()

    val esContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.SPANISH)
    assertEquals("Registrar Trabajo", esContext.getString(R.string.dialog_add_log_title))
    assertEquals("Añadir Nueva Planta", esContext.getString(R.string.dialog_add_plant_title))
    assertEquals("Hoy", esContext.getString(R.string.date_today))
    assertEquals("Ayer", esContext.getString(R.string.date_yesterday))
    assertEquals("Asignar esta imagen", esContext.getString(R.string.btn_assign_this_image))
    assertEquals("Fecha de la foto: 25/07/2026", esContext.getString(R.string.dialog_add_photo_date_label, "25/07/2026"))
    assertEquals("No hay fotos de evolución disponibles. Añade fotos de evolución para seleccionarlas como foto de perfil.", esContext.getString(R.string.no_evolution_photos_available))
    assertEquals("Soporte y Contacto", esContext.getString(R.string.settings_section_contact))
    assertEquals("Contactar por Email", esContext.getString(R.string.settings_btn_contact))
    assertEquals("Envía tus comentarios o problemas a sergio.applications@gmail.com", esContext.getString(R.string.settings_desc_contact))

    val enContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ENGLISH)
    assertEquals("Appearance & Theme", enContext.getString(R.string.settings_section_theme))
    assertEquals("Watering", enContext.getString(R.string.task_type_watering))
    assertEquals("Record Work", enContext.getString(R.string.dialog_add_log_title))
    assertEquals("Add New Plant", enContext.getString(R.string.dialog_add_plant_title))
    assertEquals("Today", enContext.getString(R.string.date_today))
    assertEquals("Yesterday", enContext.getString(R.string.date_yesterday))
    assertEquals("Assign this image", enContext.getString(R.string.btn_assign_this_image))
    assertEquals("Photo date: 25/07/2026", enContext.getString(R.string.dialog_add_photo_date_label, "25/07/2026"))
    assertEquals("No evolution photos available. Add evolution photos to select them as profile picture.", enContext.getString(R.string.no_evolution_photos_available))
    assertEquals("Support & Contact", enContext.getString(R.string.settings_section_contact))
    assertEquals("Contact by Email", enContext.getString(R.string.settings_btn_contact))
    assertEquals("Send your feedback or issues to sergio.applications@gmail.com", enContext.getString(R.string.settings_desc_contact))

    val frContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.FRENCH)
    assertEquals("Apparence et Thème", frContext.getString(R.string.settings_section_theme))
    assertEquals("Arrosage", frContext.getString(R.string.task_type_watering))
    assertEquals("Enregistrer un travail", frContext.getString(R.string.dialog_add_log_title))
    assertEquals("Ajouter une nouvelle plante", frContext.getString(R.string.dialog_add_plant_title))
    assertEquals("Aujourd'hui", frContext.getString(R.string.date_today))
    assertEquals("Hier", frContext.getString(R.string.date_yesterday))
    assertEquals("Date de la photo : 25/07/2026", frContext.getString(R.string.dialog_add_photo_date_label, "25/07/2026"))
    assertEquals("Aucune photo d'évolution disponible. Ajoutez des photos d'évolution pour les sélectionner comme photo de profil.", frContext.getString(R.string.no_evolution_photos_available))
    assertEquals("Support et contact", frContext.getString(R.string.settings_section_contact))
    assertEquals("Contacter par e-mail", frContext.getString(R.string.settings_btn_contact))
    assertEquals("Envoyez vos commentaires ou problèmes à sergio.applications@gmail.com", frContext.getString(R.string.settings_desc_contact))

    val itContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ITALIAN)
    assertEquals("Aspetto e Tema", itContext.getString(R.string.settings_section_theme))
    assertEquals("Annaffiatura", itContext.getString(R.string.task_type_watering))
    assertEquals("Registra lavoro", itContext.getString(R.string.dialog_add_log_title))
    assertEquals("Aggiungi nuova pianta", itContext.getString(R.string.dialog_add_plant_title))
    assertEquals("Oggi", itContext.getString(R.string.date_today))
    assertEquals("Ieri", itContext.getString(R.string.date_yesterday))
    assertEquals("Data della foto: 25/07/2026", itContext.getString(R.string.dialog_add_photo_date_label, "25/07/2026"))
    assertEquals("Nessuna foto di evoluzione disponibile. Aggiungi foto di evoluzione per selezionarle come foto del profilo.", itContext.getString(R.string.no_evolution_photos_available))
    assertEquals("Supporto e Contatto", itContext.getString(R.string.settings_section_contact))
    assertEquals("Contatta via Email", itContext.getString(R.string.settings_btn_contact))
    assertEquals("Invia feedback o problemi a sergio.applications@gmail.com", itContext.getString(R.string.settings_desc_contact))
  }

  @Test
  fun `verify chronology item sorting order`() {
    val photo1 = org.bergidum.bonsaidroid.data.PlantPhoto(
      id = 1,
      plantId = 1,
      imageUri = "uri1",
      notes = "notes1",
      addedDate = 1000L
    )
    val photo2 = org.bergidum.bonsaidroid.data.PlantPhoto(
      id = 2,
      plantId = 1,
      imageUri = "uri2",
      notes = "notes2",
      addedDate = 3000L
    )
    val log1 = org.bergidum.bonsaidroid.data.PlantWorkLog(
      id = 1,
      plantId = 1,
      plantName = "My Plant",
      taskType = "task",
      notes = "notes",
      rating = 5,
      workDate = 2000L
    )

    val items = listOf(
      org.bergidum.bonsaidroid.LogChronologyItem(log1),
      org.bergidum.bonsaidroid.PhotoChronologyItem(photo1),
      org.bergidum.bonsaidroid.PhotoChronologyItem(photo2)
    )

    val sorted = items.sortedByDescending { it.date }
    assertEquals("photo_2", sorted[0].id)
    assertEquals("log_1", sorted[1].id)
    assertEquals("photo_1", sorted[2].id)
  }

  @Test
  fun `verify getPlantVectorIcon always returns Park icon`() {
    val iconForFern = org.bergidum.bonsaidroid.getPlantVectorIcon("🌿")
    val iconForCactus = org.bergidum.bonsaidroid.getPlantVectorIcon("🌵")
    val iconForDefault = org.bergidum.bonsaidroid.getPlantVectorIcon("whatever")

    assertEquals(androidx.compose.material.icons.Icons.Default.Park, iconForFern)
    assertEquals(androidx.compose.material.icons.Icons.Default.Park, iconForCactus)
    assertEquals(androidx.compose.material.icons.Icons.Default.Park, iconForDefault)
  }

  @Test
  fun `verify date labels in different languages`() {
    val context = ApplicationProvider.getApplicationContext<Context>()

    val esContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.SPANISH)
    assertEquals("Fecha de obtención (DD/MM/AAAA)", esContext.getString(R.string.dialog_add_plant_acquired_date_label))
    assertEquals("Fecha del trabajo (DD/MM/AAAA)", esContext.getString(R.string.dialog_add_log_date_label))

    val enContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ENGLISH)
    assertEquals("Acquisition Date (DD/MM/YYYY)", enContext.getString(R.string.dialog_add_plant_acquired_date_label))
    assertEquals("Work Date (DD/MM/YYYY)", enContext.getString(R.string.dialog_add_log_date_label))

    val frContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.FRENCH)
    assertEquals("Date d'obtention (JJ/MM/AAAA)", frContext.getString(R.string.dialog_add_plant_acquired_date_label))
    assertEquals("Date du travail (JJ/MM/AAAA)", frContext.getString(R.string.dialog_add_log_date_label))

    val itContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ITALIAN)
    assertEquals("Data di acquisizione (GG/MM/AAAA)", itContext.getString(R.string.dialog_add_plant_acquired_date_label))
    assertEquals("Data del lavoro (GG/MM/AAAA)", itContext.getString(R.string.dialog_add_log_date_label))
  }

  @Test
  fun `verify telemetry settings toggle and persist`() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val app = context.applicationContext as android.app.Application
    val viewModel = org.bergidum.bonsaidroid.ui.PlantViewModel(app)

    // Default should be true
    org.junit.Assert.assertTrue(viewModel.isTelemetryEnabled.value)

    // Set to false
    viewModel.setTelemetryEnabled(false)
    org.junit.Assert.assertFalse(viewModel.isTelemetryEnabled.value)

    // Check SharedPreferences directly or recreate ViewModel to verify persistence
    val viewModel2 = org.bergidum.bonsaidroid.ui.PlantViewModel(app)
    org.junit.Assert.assertFalse(viewModel2.isTelemetryEnabled.value)

    // Set back to true
    viewModel2.setTelemetryEnabled(true)
    org.junit.Assert.assertTrue(viewModel2.isTelemetryEnabled.value)
  }

  @Test
  fun `verify telemetry privacy translations`() {
    val context = ApplicationProvider.getApplicationContext<Context>()

    val esContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.SPANISH)
    assertEquals("Privacidad y Telemetría", esContext.getString(R.string.settings_section_privacy))
    assertEquals("Enviar datos de rendimiento y fallos", esContext.getString(R.string.settings_telemetry_title))

    val enContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ENGLISH)
    assertEquals("Privacy and Telemetry", enContext.getString(R.string.settings_section_privacy))
    assertEquals("Send performance data and crashes", enContext.getString(R.string.settings_telemetry_title))

    val frContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.FRENCH)
    assertEquals("Confidentialité et Télémétrie", frContext.getString(R.string.settings_section_privacy))
    assertEquals("Envoyer les données de performance et de crash", frContext.getString(R.string.settings_telemetry_title))

    val itContext = org.bergidum.bonsaidroid.data.getLocalizedContext(context, org.bergidum.bonsaidroid.ui.AppLanguage.ITALIAN)
    assertEquals("Privacy e Telemetria", itContext.getString(R.string.settings_section_privacy))
    assertEquals("Invia dati sulle prestazioni e crash", itContext.getString(R.string.settings_telemetry_title))
  }
}
