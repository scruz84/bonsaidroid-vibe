package org.bergidum.bonsaidroid

import org.bergidum.bonsaidroid.R
import android.os.Bundle
import android.widget.Toast
import android.content.Context
import android.content.ContextWrapper
import androidx.activity.ComponentActivity
import androidx.activity.compose.LocalActivityResultRegistryOwner
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.ActivityResultRegistry
import androidx.activity.result.ActivityResultRegistryOwner
import androidx.activity.result.contract.ActivityResultContract
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityOptionsCompat
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import coil.compose.AsyncImage
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import org.bergidum.bonsaidroid.data.Plant
import org.bergidum.bonsaidroid.data.PlantPhoto
import org.bergidum.bonsaidroid.data.PlantWorkLog
import org.bergidum.bonsaidroid.data.WorkTaskType
import org.bergidum.bonsaidroid.data.BonsaiSpecies
import org.bergidum.bonsaidroid.data.BonsaiSpeciesRegistry
import org.bergidum.bonsaidroid.data.getDisplayName
import org.bergidum.bonsaidroid.data.getDisplayNameWithEmoji
import org.bergidum.bonsaidroid.data.getLocalizedContext
import org.bergidum.bonsaidroid.ui.AppLanguage
import org.bergidum.bonsaidroid.ui.PlantViewModel
import org.bergidum.bonsaidroid.ui.theme.MyApplicationTheme
import org.bergidum.bonsaidroid.ui.theme.ThemeMode
import org.bergidum.bonsaidroid.ui.theme.PolishAccent
import org.bergidum.bonsaidroid.ui.theme.PolishOnAccent
import org.bergidum.bonsaidroid.ui.theme.PolishPrimary
import org.bergidum.bonsaidroid.ui.theme.PolishSecondary
import org.bergidum.bonsaidroid.ui.theme.SoftGray
import androidx.compose.ui.graphics.vector.ImageVector
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

fun getPlantVectorIcon(emojiKey: String): ImageVector {
  return Icons.Default.Park
}

@Composable
fun getLocalizedSpeciesName(speciesName: String): String {
  val matched = remember(speciesName) {
    BonsaiSpeciesRegistry.speciesList.find {
      it.commonName.equals(speciesName, ignoreCase = true) ||
      it.scientificName.equals(speciesName, ignoreCase = true)
    }
  }
  return if (matched != null) stringResource(id = matched.nameRes) else speciesName
}

fun getPhotoInternalDate(context: Context, uriString: String): Long? {
  try {
    val uri = android.net.Uri.parse(uriString)
    context.contentResolver.openInputStream(uri)?.use { inputStream ->
      val exif = android.media.ExifInterface(inputStream)
      val dateStr = exif.getAttribute(android.media.ExifInterface.TAG_DATETIME_ORIGINAL)
        ?: exif.getAttribute(android.media.ExifInterface.TAG_DATETIME)
      if (!dateStr.isNullOrBlank()) {
        val sdf = SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US)
        return sdf.parse(dateStr)?.time
      }
    }
  } catch (e: Exception) {
    // ignore
  }
  return null
}

fun findActivityResultRegistryOwner(context: Context): ActivityResultRegistryOwner? {
  var c = context
  while (c is ContextWrapper) {
    if (c is ActivityResultRegistryOwner) return c
    c = c.baseContext
  }
  return null
}

fun findActivity(context: Context): android.app.Activity? {
  var c = context
  while (c is ContextWrapper) {
    if (c is android.app.Activity) return c
    c = c.baseContext
  }
  return null
}

@OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)
@Composable
fun BonsaiDatePickerDialog(
  initialDateMillis: Long,
  onDateSelected: (Long) -> Unit,
  onDismiss: () -> Unit
) {
  val datePickerState = rememberDatePickerState(initialSelectedDateMillis = initialDateMillis)
  DatePickerDialog(
    onDismissRequest = onDismiss,
    confirmButton = {
      TextButton(
        onClick = {
          datePickerState.selectedDateMillis?.let { onDateSelected(it) }
          onDismiss()
        }
      ) {
        Text(stringResource(id = android.R.string.ok))
      }
    },
    dismissButton = {
      TextButton(onClick = onDismiss) {
        Text(stringResource(id = R.string.btn_cancel))
      }
    }
  ) {
    DatePicker(state = datePickerState)
  }
}

@Composable
fun EnsureActivityResultRegistryOwner(content: @Composable () -> Unit) {
  val currentOwner = LocalActivityResultRegistryOwner.current
  if (currentOwner != null) {
    content()
  } else {
    val context = LocalContext.current
    val owner = remember(context) {
      findActivityResultRegistryOwner(context) ?: object : ActivityResultRegistryOwner {
        override val activityResultRegistry = object : ActivityResultRegistry() {
          override fun <I : Any?, O : Any?> onLaunch(
            requestCode: Int,
            contract: ActivityResultContract<I, O>,
            input: I,
            options: ActivityOptionsCompat?
          ) {}
        }
      }
    }
    CompositionLocalProvider(
      LocalActivityResultRegistryOwner provides owner,
      content = content
    )
  }
}

class MainActivity : ComponentActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    enableEdgeToEdge()
    setContent {
      val viewModel: PlantViewModel = viewModel()
      val themeMode by viewModel.themeMode.collectAsStateWithLifecycle()
      val appLanguage by viewModel.appLanguage.collectAsStateWithLifecycle()
      val context = LocalContext.current

      val localizedContext = remember(appLanguage, context) {
        getLocalizedContext(context, appLanguage)
      }

      val activityResultRegistryOwner = remember(context) {
        findActivityResultRegistryOwner(context) ?: (this@MainActivity as ActivityResultRegistryOwner)
      }

      CompositionLocalProvider(
        LocalContext provides localizedContext,
        LocalConfiguration provides localizedContext.resources.configuration,
        LocalActivityResultRegistryOwner provides activityResultRegistryOwner
      ) {
        MyApplicationTheme(themeMode = themeMode) {
          Scaffold(
            modifier = Modifier.fillMaxSize()
          ) { innerPadding ->
            PlantAppScreen(
              viewModel = viewModel,
              modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
            )
          }
        }
      }
    }
  }
}

@Composable
fun PlantAppScreen(
  modifier: Modifier = Modifier,
  viewModel: PlantViewModel = viewModel()
) {
  EnsureActivityResultRegistryOwner {
    PlantAppScreenContent(
      modifier = modifier,
      viewModel = viewModel
    )
  }
}

@Composable
private fun PlantAppScreenContent(
  modifier: Modifier = Modifier,
  viewModel: PlantViewModel = viewModel()
) {
  val context = LocalContext.current
  val clipboardManager = LocalClipboardManager.current
  val plants by viewModel.allPlants.collectAsStateWithLifecycle()
  val logs by viewModel.filteredWorkLogs.collectAsStateWithLifecycle()
  val allLogsRaw by viewModel.allWorkLogs.collectAsStateWithLifecycle()
  
  // Search and filter states
  val searchQuery by viewModel.searchQuery.collectAsStateWithLifecycle()
  val filterTaskType by viewModel.filterTaskType.collectAsStateWithLifecycle()
  val filterPlantId by viewModel.filterPlantId.collectAsStateWithLifecycle()

  // App dialog visible states
  var showAddPlantDialog by remember { mutableStateOf(false) }
  var showAddLogDialog by remember { mutableStateOf(false) }
  var showClearConfirmDialog by remember { mutableStateOf(false) }
  var showHelpProgressDialog by remember { mutableStateOf(false) }
  var showBonsaiPhotosDialog by remember { mutableStateOf(false) }
  var selectedPlantForPhotos by remember { mutableStateOf<Plant?>(null) }
  var selectedPlantForDetail by remember { mutableStateOf<Plant?>(null) }
  var preselectedPlantForLog by remember { mutableStateOf<Plant?>(null) }
  var plantToDelete by remember { mutableStateOf<Plant?>(null) }
  var logToDelete by remember { mutableStateOf<PlantWorkLog?>(null) }
  var editingLog by remember { mutableStateOf<PlantWorkLog?>(null) }

  // Tabs state: 0 = Historial/Inicio, 1 = Mis Plantas, 2 = Ajustes (Data management)
  var selectedTab by remember { mutableStateOf(0) }

  // System document file picker launchers
  val createDocumentLauncher = rememberLauncherForActivityResult(
    contract = ActivityResultContracts.CreateDocument("application/json")
  ) { uri ->
    uri?.let {
      try {
        context.contentResolver.openOutputStream(it)?.use { outputStream ->
          val json = viewModel.exportBackup()
          outputStream.write(json.toByteArray())
          Toast.makeText(
            context,
            context.getString(R.string.toast_export_success),
            Toast.LENGTH_SHORT
          ).show()
        }
      } catch (e: Exception) {
        val errorMsg = context.getString(R.string.toast_error_prefix, e.localizedMessage ?: "")
        Toast.makeText(context, errorMsg, Toast.LENGTH_LONG).show()
      }
    }
  }

  val openDocumentLauncher = rememberLauncherForActivityResult(
    contract = ActivityResultContracts.OpenDocument()
  ) { uri ->
    uri?.let {
      try {
        context.contentResolver.openInputStream(it)?.use { inputStream ->
          val json = inputStream.bufferedReader().use { reader -> reader.readText() }
          viewModel.importBackup(
            jsonString = json,
            onSuccess = {
              Toast.makeText(
                context,
                context.getString(R.string.toast_import_success),
                Toast.LENGTH_SHORT
              ).show()
            },
            onError = { error ->
              val errorMsg = context.getString(R.string.toast_error_prefix, error)
              Toast.makeText(context, errorMsg, Toast.LENGTH_LONG).show()
            }
          )
        }
      } catch (e: Exception) {
        val errorMsg = context.getString(R.string.toast_error_prefix, e.localizedMessage ?: "")
        Toast.makeText(context, errorMsg, Toast.LENGTH_LONG).show()
      }
    }
  }

  // Calculate stats for weekly progress card
  val weeklyLogs = remember(allLogsRaw) {
    val sevenDaysAgo = System.currentTimeMillis() - 7 * 24 * 3600 * 1000L
    allLogsRaw.count { it.workDate >= sevenDaysAgo }
  }
  
  val tasksCountText = remember(weeklyLogs, allLogsRaw) {
    if (weeklyLogs > 0) {
      "$weeklyLogs " + context.getString(R.string.title_filter_jobs).lowercase(Locale.getDefault())
    } else {
      "${allLogsRaw.size} " + context.getString(R.string.title_filter_jobs).lowercase(Locale.getDefault())
    }
  }

  val progressPercent = remember(allLogsRaw) {
    if (allLogsRaw.isEmpty()) {
      82
    } else {
      val healthyLogs = allLogsRaw.count { it.rating >= 4 }
      (healthyLogs * 100) / allLogsRaw.size
    }
  }

  Scaffold(
    modifier = modifier,
    bottomBar = {
      // Bottom Navigation modeled exactly from the Professional Polish design
      Surface(
        color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f),
        modifier = Modifier
          .fillMaxWidth()
          .height(80.dp)
          .border(
            width = 1.dp,
            color = MaterialTheme.colorScheme.outline.copy(alpha = 0.2f)
          )
      ) {
        Row(
          modifier = Modifier.fillMaxSize(),
          horizontalArrangement = Arrangement.SpaceAround,
          verticalAlignment = Alignment.CenterVertically
        ) {
          // Tab 0: Inicio
          BottomNavItem(
            selected = selectedTab == 0,
            onClick = { selectedTab = 0 },
            icon = Icons.Default.Assignment,
            label = stringResource(id = R.string.tab_home),
            testTag = "tab_history"
          )

          // Tab 1: Plantas
          BottomNavItem(
            selected = selectedTab == 1,
            onClick = { selectedTab = 1 },
            icon = Icons.Default.Yard,
            label = stringResource(id = R.string.tab_plants),
            testTag = "tab_plants"
          )

          // Tab 2: Ajustes
          BottomNavItem(
            selected = selectedTab == 2,
            onClick = { selectedTab = 2 },
            icon = Icons.Default.Settings,
            label = stringResource(id = R.string.tab_settings),
            testTag = "tab_settings"
          )
        }
      }
    },
    floatingActionButton = {
      // Show FAB only on Home (0) and Plants (1) tabs
      if (selectedTab != 2) {
        FloatingActionButton(
          onClick = {
            if (selectedTab == 1) {
              showAddPlantDialog = true
            } else {
              if (plants.isEmpty()) {
                Toast.makeText(
                  context,
                  context.getString(R.string.toast_need_plant_first),
                  Toast.LENGTH_SHORT
                ).show()
                showAddPlantDialog = true
              } else {
                preselectedPlantForLog = null
                showAddLogDialog = true
              }
            }
          },
          containerColor = MaterialTheme.colorScheme.primaryContainer,
          contentColor = MaterialTheme.colorScheme.onPrimaryContainer,
          shape = RoundedCornerShape(24.dp),
          modifier = Modifier
            .size(64.dp)
            .testTag(if (selectedTab == 1) "add_plant_button" else "add_log_button")
        ) {
          Icon(
            imageVector = Icons.Default.Add,
            contentDescription = stringResource(id = R.string.accessibility_new_element),
            modifier = Modifier.size(32.dp)
          )
        }
      }
    }
  ) { contentPadding ->
    Column(
      modifier = Modifier
        .fillMaxSize()
        .background(MaterialTheme.colorScheme.background)
        .padding(contentPadding)
    ) {
      // 1. Professional Polish Header based on tab
      HeaderSection(
        title = when (selectedTab) {
          1 -> stringResource(id = R.string.title_plants)
          2 -> stringResource(id = R.string.title_settings)
          else -> stringResource(id = R.string.title_logbook)
        },
        subtitle = when (selectedTab) {
          1 -> stringResource(id = R.string.subtitle_plants)
          2 -> stringResource(id = R.string.subtitle_settings)
          else -> stringResource(id = R.string.subtitle_logbook)
        }
      )

      // 2. Weekly Progress banner (rendered on the main log feed/Home view)
      if (selectedTab == 0) {
        WeeklyProgressCard(
          tasksText = tasksCountText,
          percentage = progressPercent,
          onHelpClick = { showHelpProgressDialog = true }
        )
      }

      // 3. Tab Body Content
      when (selectedTab) {
        0 -> {
          // ---------------- HISTORIAL TAB (HOME) ----------------
          Column(
            modifier = Modifier
              .fillMaxWidth()
              .padding(horizontal = 16.dp)
          ) {
            // Search Box with refined rounded outlines
            OutlinedTextField(
              value = searchQuery,
              onValueChange = { viewModel.searchQuery.value = it },
              placeholder = { Text(stringResource(id = R.string.search_placeholder), fontSize = 14.sp) },
              leadingIcon = { Icon(Icons.Default.Search, contentDescription = stringResource(id = R.string.accessibility_search)) },
              trailingIcon = {
                if (searchQuery.isNotEmpty()) {
                  IconButton(onClick = { viewModel.searchQuery.value = "" }) {
                    Icon(Icons.Default.Clear, contentDescription = stringResource(id = R.string.accessibility_clear))
                  }
                }
              },
              singleLine = true,
              shape = RoundedCornerShape(24.dp),
              keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
              modifier = Modifier
                .fillMaxWidth()
                .height(52.dp)
                .testTag("search_field"),
              colors = OutlinedTextFieldDefaults.colors(
                focusedContainerColor = MaterialTheme.colorScheme.surface,
                unfocusedContainerColor = MaterialTheme.colorScheme.surface,
                focusedBorderColor = MaterialTheme.colorScheme.primary,
                unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
              )
            )

            Spacer(modifier = Modifier.height(12.dp))

            // Filter bar
            Text(
              text = stringResource(id = R.string.title_filter_jobs),
              fontSize = 11.sp,
              fontWeight = FontWeight.Bold,
              color = SoftGray,
              letterSpacing = 1.sp,
              modifier = Modifier.padding(start = 4.dp, bottom = 6.dp)
            )

            LazyRow(
              horizontalArrangement = Arrangement.spacedBy(8.dp),
              verticalAlignment = Alignment.CenterVertically,
              modifier = Modifier.fillMaxWidth()
            ) {
              item {
                CustomChip(
                  selected = filterTaskType == null,
                  onClick = { viewModel.filterTaskType.value = null },
                  label = stringResource(id = R.string.filter_all)
                )
              }

              items(WorkTaskType.entries) { taskEnum ->
                val taskLabel = taskEnum.getDisplayName()
                val isSelected = filterTaskType == taskEnum.key || filterTaskType == taskLabel || filterTaskType == taskEnum.getDisplayNameWithEmoji()
                CustomChip(
                  selected = isSelected,
                  onClick = {
                    viewModel.filterTaskType.value = if (isSelected) null else taskEnum.key
                  },
                  label = taskLabel,
                  icon = taskEnum.icon
                )
              }
            }

            // Active plant filter notification
            if (filterPlantId != null) {
              val selectedPlant = plants.find { it.id == filterPlantId }
              if (selectedPlant != null) {
                Surface(
                  shape = RoundedCornerShape(12.dp),
                  color = MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.35f),
                  modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 8.dp)
                ) {
                  Row(
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                  ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                      Icon(
                        imageVector = getPlantVectorIcon(selectedPlant.emoji),
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(18.dp).padding(end = 4.dp)
                      )
                      Spacer(modifier = Modifier.width(4.dp))
                      Text(
                        text = context.getString(R.string.filter_by_plant, selectedPlant.name),
                        fontSize = 12.sp,
                        color = MaterialTheme.colorScheme.onPrimaryContainer,
                        fontWeight = FontWeight.Medium
                      )
                    }
                    IconButton(
                      onClick = { viewModel.filterPlantId.value = null },
                      modifier = Modifier.size(24.dp)
                    ) {
                      Icon(
                        Icons.Default.Close,
                        contentDescription = stringResource(id = R.string.accessibility_close_filter),
                        modifier = Modifier.size(14.dp),
                        tint = MaterialTheme.colorScheme.onPrimaryContainer
                      )
                    }
                  }
                }
              }
            }
          }

          Spacer(modifier = Modifier.height(12.dp))

          // Recent Logs title header
          Text(
            text = stringResource(id = R.string.title_recents),
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            color = SoftGray,
            letterSpacing = 1.sp,
            modifier = Modifier.padding(horizontal = 20.dp, vertical = 4.dp)
          )

          // Logs List
          if (logs.isEmpty()) {
            EmptyLogsState(
              hasPlants = plants.isNotEmpty(),
              onAddPlantClick = { showAddPlantDialog = true },
              onAddLogClick = { showAddLogDialog = true }
            )
          } else {
            LazyColumn(
              modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
              contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
              verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
              items(logs, key = { it.id }) { log ->
                WorkLogCard(
                  log = log,
                  onDelete = { logToDelete = log },
                  onEdit = { editingLog = log }
                )
              }
            }
          }
        }

        1 -> {
          // ---------------- MIS PLANTAS TAB ----------------
          Text(
            text = stringResource(id = R.string.title_plants).uppercase(Locale.getDefault()),
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            color = SoftGray,
            letterSpacing = 1.sp,
            modifier = Modifier.padding(horizontal = 20.dp, vertical = 4.dp)
          )

          if (plants.isEmpty()) {
            EmptyPlantsState(onAddClick = { showAddPlantDialog = true })
          } else {
            LazyColumn(
              modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
              contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
              verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
              items(plants, key = { it.id }) { plant ->
                PlantCard(
                  plant = plant,
                  onDelete = { plantToDelete = plant },
                  onFilter = {
                    // Filter logs by this plant and switch to Historial tab
                    viewModel.filterPlantId.value = plant.id
                    selectedTab = 0
                  },
                  onQuickAction = { taskType ->
                    viewModel.addWorkLog(
                      plantId = plant.id,
                      plantName = plant.name,
                      taskType = taskType,
                      notes = context.getString(R.string.quick_log_from_plant_sheet_notes),
                      rating = 5
                    )
                    val formatMsg = context.getString(R.string.toast_quick_action_success, taskType, plant.name)
                    Toast.makeText(context, formatMsg, Toast.LENGTH_SHORT).show()
                  },
                  onAddCustomLog = {
                    preselectedPlantForLog = plant
                    showAddLogDialog = true
                  },
                  onViewPhotos = {
                    selectedPlantForDetail = plant
                  },
                  onOpenDetail = {
                    selectedPlantForDetail = plant
                  }
                )
              }
            }
          }
        }

        2 -> {
          // ---------------- SETTINGS TAB (FULL MANAGEMENT) ----------------
          SettingsScreen(
            viewModel = viewModel,
            onShowClearConfirmDialog = { showClearConfirmDialog = true },
            onCreateFileBackup = {
              val backupFilename = "trabajo_plantas_backup_${System.currentTimeMillis()}.json"
              createDocumentLauncher.launch(backupFilename)
            },
            onOpenFileBackup = {
              openDocumentLauncher.launch(arrayOf("application/json"))
            },
            modifier = Modifier
              .fillMaxWidth()
              .weight(1f)
          )
        }
      }
    }
  }

  // Dialogs
  if (showAddPlantDialog) {
    AddPlantDialog(
      onDismiss = { showAddPlantDialog = false },
      onConfirm = { name, type, location, emoji, acquiredDate, notes ->
        viewModel.addPlant(name, type, location, emoji, acquiredDate, notes)
        showAddPlantDialog = false
        val msg = context.getString(R.string.toast_plant_added, name)
        Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
      }
    )
  }

  if (showAddLogDialog) {
    AddLogDialog(
      plants = plants,
      preselectedPlant = preselectedPlantForLog,
      onDismiss = { showAddLogDialog = false },
      onConfirm = { selectedPlants, taskType, notes, rating, workDate ->
        viewModel.addWorkLogsForPlants(
          plants = selectedPlants,
          taskType = taskType,
          notes = notes,
          rating = rating,
          workDate = workDate
        )
        showAddLogDialog = false
        val msg = if (selectedPlants.size == 1) {
          context.getString(R.string.toast_log_added, selectedPlants.first().name)
        } else {
          context.getString(R.string.toast_multiple_logs_added, selectedPlants.size)
        }
        Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
      }
    )
  }

  if (showHelpProgressDialog) {
    AlertDialog(
      onDismissRequest = { showHelpProgressDialog = false },
      icon = {
        Icon(
          imageVector = Icons.Default.HelpOutline,
          contentDescription = null,
          tint = PolishPrimary
        )
      },
      title = {
        Text(
          text = stringResource(id = R.string.help_progress_percentage_title),
          fontWeight = FontWeight.Bold,
          textAlign = TextAlign.Center
        )
      },
      text = {
        Text(
          text = stringResource(id = R.string.help_progress_percentage_desc),
          fontSize = 14.sp,
          color = MaterialTheme.colorScheme.onSurfaceVariant
        )
      },
      confirmButton = {
        Button(
          onClick = { showHelpProgressDialog = false },
          colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
          modifier = Modifier.testTag("dialog_help_progress_ok_btn")
        ) {
          Text(
            text = stringResource(id = R.string.btn_understood),
            color = Color.White
          )
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (plantToDelete != null) {
    val plant = plantToDelete!!
    AlertDialog(
      onDismissRequest = { plantToDelete = null },
      icon = {
        Icon(
          imageVector = Icons.Default.Warning,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.error
        )
      },
      title = { Text(stringResource(id = R.string.dialog_delete_plant_title)) },
      text = { Text(stringResource(id = R.string.dialog_delete_plant_message, plant.name)) },
      confirmButton = {
        Button(
          onClick = {
            viewModel.deletePlant(plant.id)
            plantToDelete = null
          },
          colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
        ) {
          Text(stringResource(id = R.string.btn_delete))
        }
      },
      dismissButton = {
        TextButton(onClick = { plantToDelete = null }) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (logToDelete != null) {
    val log = logToDelete!!
    AlertDialog(
      onDismissRequest = { logToDelete = null },
      icon = {
        Icon(
          imageVector = Icons.Default.Warning,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.error
        )
      },
      title = { Text(stringResource(id = R.string.dialog_delete_log_title)) },
      text = { Text(stringResource(id = R.string.dialog_delete_log_message, log.plantName)) },
      confirmButton = {
        Button(
          onClick = {
            viewModel.deleteWorkLog(log.id)
            logToDelete = null
          },
          colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
        ) {
          Text(stringResource(id = R.string.btn_delete))
        }
      },
      dismissButton = {
        TextButton(onClick = { logToDelete = null }) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (showClearConfirmDialog) {
    AlertDialog(
      onDismissRequest = { showClearConfirmDialog = false },
      icon = {
        Icon(
          imageVector = Icons.Default.Warning,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.error
        )
      },
      title = { Text(stringResource(id = R.string.dialog_clear_confirm_title)) },
      text = { Text(stringResource(id = R.string.dialog_clear_confirm_message)) },
      confirmButton = {
        Button(
          onClick = {
            viewModel.clearAllData(onSuccess = {
              showClearConfirmDialog = false
              Toast.makeText(context, context.getString(R.string.toast_clear_success), Toast.LENGTH_SHORT).show()
            })
          },
          colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
        ) {
          Text(stringResource(id = R.string.btn_delete_all_confirm))
        }
      },
      dismissButton = {
        TextButton(onClick = { showClearConfirmDialog = false }) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (editingLog != null) {
    EditWorkLogDialog(
      log = editingLog!!,
      onDismiss = { editingLog = null },
      onConfirm = { updatedLog ->
        viewModel.updateWorkLog(updatedLog)
        Toast.makeText(context, context.getString(R.string.toast_log_updated), Toast.LENGTH_SHORT).show()
        editingLog = null
      }
    )
  }

  if (selectedPlantForDetail != null) {
    val currentPlant = plants.find { it.id == selectedPlantForDetail?.id } ?: selectedPlantForDetail!!
    PlantDetailDialog(
      plant = currentPlant,
      viewModel = viewModel,
      onDismiss = { selectedPlantForDetail = null },
      onDeletePlant = { plant ->
        selectedPlantForDetail = null
        plantToDelete = plant
      }
    )
  }
}

// ---------------- SETTINGS SCREEN ----------------

@Composable
fun SettingsScreen(
  viewModel: PlantViewModel,
  onShowClearConfirmDialog: () -> Unit,
  onCreateFileBackup: () -> Unit,
  onOpenFileBackup: () -> Unit,
  modifier: Modifier = Modifier
) {
  LazyColumn(
    modifier = modifier,
    contentPadding = PaddingValues(16.dp),
    verticalArrangement = Arrangement.spacedBy(16.dp)
  ) {
    // ---------------- LANGUAGE SECTION ----------------
    item {
      Text(
        text = stringResource(id = R.string.settings_section_language).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(bottom = 8.dp)
      )
    }

    item {
      val currentLanguage by viewModel.appLanguage.collectAsStateWithLifecycle()

      Card(
        modifier = Modifier
          .fillMaxWidth()
          .border(
            width = 1.dp,
            color = MaterialTheme.colorScheme.outline.copy(alpha = 0.3f),
            shape = RoundedCornerShape(20.dp)
          ),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f))
      ) {
        Column(
          modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp)
        ) {
          Row(
            verticalAlignment = Alignment.CenterVertically
          ) {
            Box(
              modifier = Modifier
                .size(44.dp)
                .clip(RoundedCornerShape(12.dp))
                .background(PolishPrimary.copy(alpha = 0.12f)),
              contentAlignment = Alignment.Center
            ) {
              Icon(
                imageVector = Icons.Default.Language,
                contentDescription = null,
                tint = PolishPrimary,
                modifier = Modifier.size(24.dp)
              )
            }

            Spacer(modifier = Modifier.width(16.dp))

            Column {
              Text(
                text = stringResource(id = R.string.settings_language_title),
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface
              )
              Text(
                text = stringResource(id = R.string.settings_language_desc),
                fontSize = 12.sp,
                color = SoftGray
              )
            }
          }

          Spacer(modifier = Modifier.height(16.dp))

          val langOptions = listOf(
            Triple(AppLanguage.SYSTEM, stringResource(id = R.string.lang_option_system), "🌐"),
            Triple(AppLanguage.SPANISH, stringResource(id = R.string.lang_option_es), "🇪🇸"),
            Triple(AppLanguage.ENGLISH, stringResource(id = R.string.lang_option_en), "🇬🇧"),
            Triple(AppLanguage.FRENCH, stringResource(id = R.string.lang_option_fr), "🇫🇷"),
            Triple(AppLanguage.ITALIAN, stringResource(id = R.string.lang_option_it), "🇮🇹")
          )

          var langDropdownExpanded by remember { mutableStateOf(false) }
          val selectedOption = langOptions.find { it.first == currentLanguage } ?: langOptions.first()

          Box(
            modifier = Modifier
              .fillMaxWidth()
              .testTag("language_dropdown")
          ) {
            Surface(
              onClick = { langDropdownExpanded = true },
              shape = RoundedCornerShape(12.dp),
              color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f),
              border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)),
              modifier = Modifier.fillMaxWidth()
            ) {
              Row(
                modifier = Modifier
                  .fillMaxWidth()
                  .padding(horizontal = 16.dp, vertical = 12.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
              ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                  Text(selectedOption.third, fontSize = 18.sp)
                  Spacer(modifier = Modifier.width(10.dp))
                  Text(
                    text = selectedOption.second,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Medium,
                    color = MaterialTheme.colorScheme.onSurface
                  )
                }
                Icon(
                  imageVector = if (langDropdownExpanded) Icons.Default.ArrowDropUp else Icons.Default.ArrowDropDown,
                  contentDescription = null,
                  tint = MaterialTheme.colorScheme.onSurfaceVariant
                )
              }
            }

            DropdownMenu(
              expanded = langDropdownExpanded,
              onDismissRequest = { langDropdownExpanded = false },
              modifier = Modifier
                .fillMaxWidth(0.85f)
                .background(MaterialTheme.colorScheme.surface)
            ) {
              langOptions.forEach { (lang, label, flag) ->
                val isSelected = currentLanguage == lang
                DropdownMenuItem(
                  text = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                      Text(flag, fontSize = 18.sp)
                      Spacer(modifier = Modifier.width(12.dp))
                      Text(
                        text = label,
                        fontSize = 14.sp,
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                        color = if (isSelected) PolishPrimary else MaterialTheme.colorScheme.onSurface
                      )
                    }
                  },
                  onClick = {
                    viewModel.setAppLanguage(lang)
                    langDropdownExpanded = false
                  },
                  modifier = Modifier.testTag("lang_option_${lang.name.lowercase()}"),
                  trailingIcon = if (isSelected) {
                    {
                      Icon(
                        imageVector = Icons.Default.Check,
                        contentDescription = null,
                        tint = PolishPrimary,
                        modifier = Modifier.size(18.dp)
                      )
                    }
                  } else null
                )
              }
            }
          }
        }
      }
    }

    // ---------------- THEME SECTION ----------------
    item {
      Text(
        text = stringResource(id = R.string.settings_section_theme).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(bottom = 8.dp)
      )
    }

    item {
      val currentThemeMode by viewModel.themeMode.collectAsStateWithLifecycle()

      Card(
        modifier = Modifier
          .fillMaxWidth()
          .border(
            width = 1.dp,
            color = MaterialTheme.colorScheme.outline.copy(alpha = 0.3f),
            shape = RoundedCornerShape(20.dp)
          ),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f))
      ) {
        Column(
          modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp)
        ) {
          Row(
            verticalAlignment = Alignment.CenterVertically
          ) {
            Box(
              modifier = Modifier
                .size(44.dp)
                .clip(RoundedCornerShape(12.dp))
                .background(PolishPrimary.copy(alpha = 0.12f)),
              contentAlignment = Alignment.Center
            ) {
              Icon(
                imageVector = Icons.Default.Palette,
                contentDescription = null,
                tint = PolishPrimary,
                modifier = Modifier.size(24.dp)
              )
            }

            Spacer(modifier = Modifier.width(16.dp))

            Column {
              Text(
                text = stringResource(id = R.string.settings_theme_title),
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface
              )
              Text(
                text = stringResource(id = R.string.settings_theme_desc),
                fontSize = 12.sp,
                color = SoftGray
              )
            }
          }

          Spacer(modifier = Modifier.height(16.dp))

          Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
          ) {
            val themeOptions = listOf(
              Triple(ThemeMode.LIGHT, stringResource(id = R.string.theme_option_light), Icons.Default.WbSunny),
              Triple(ThemeMode.DARK, stringResource(id = R.string.theme_option_dark), Icons.Default.NightsStay),
              Triple(ThemeMode.SYSTEM, stringResource(id = R.string.theme_option_system), Icons.Default.SettingsSuggest)
            )

            themeOptions.forEach { (mode, label, icon) ->
              val isSelected = currentThemeMode == mode

              Surface(
                onClick = { viewModel.setThemeMode(mode) },
                shape = RoundedCornerShape(12.dp),
                color = if (isSelected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.surface,
                border = BorderStroke(
                  width = 1.dp,
                  color = if (isSelected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)
                ),
                modifier = Modifier
                  .weight(1f)
                  .testTag("theme_option_${mode.name.lowercase()}")
              ) {
                Row(
                  modifier = Modifier.padding(vertical = 10.dp, horizontal = 4.dp),
                  horizontalArrangement = Arrangement.Center,
                  verticalAlignment = Alignment.CenterVertically
                ) {
                  Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = if (isSelected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.size(16.dp)
                  )
                  Spacer(modifier = Modifier.width(4.dp))
                  Text(
                    text = label,
                    fontSize = 12.sp,
                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                    color = if (isSelected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.onSurface,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                  )
                }
              }
            }
          }
        }
      }
    }

    // ---------------- DATA MANAGEMENT SECTION ----------------
    item {
      Text(
        text = stringResource(id = R.string.settings_section_data).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(top = 8.dp, bottom = 8.dp)
      )
    }

    // 1. Export File
    item {
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_export_file),
        description = stringResource(id = R.string.settings_desc_export_file),
        icon = Icons.Default.SaveAlt,
        color = PolishPrimary,
        onClick = onCreateFileBackup
      )
    }

    // 2. Import File
    item {
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_import_file),
        description = stringResource(id = R.string.settings_desc_import_file),
        icon = Icons.Default.FileUpload,
        color = PolishSecondary,
        onClick = onOpenFileBackup
      )
    }

    // 3. Clear Database
    item {
      Spacer(modifier = Modifier.height(8.dp))
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_clear_all),
        description = stringResource(id = R.string.settings_desc_clear_all),
        icon = Icons.Default.DeleteForever,
        color = MaterialTheme.colorScheme.error,
        onClick = onShowClearConfirmDialog
      )
    }

    // Privacy and Telemetry Section
    item {
      Text(
        text = stringResource(id = R.string.settings_section_privacy).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(top = 12.dp, bottom = 8.dp)
      )
    }

    item {
      val isTelemetryEnabled by viewModel.isTelemetryEnabled.collectAsStateWithLifecycle()
      SettingsToggleCard(
        title = stringResource(id = R.string.settings_telemetry_title),
        description = stringResource(id = R.string.settings_telemetry_desc),
        icon = Icons.Default.Shield,
        color = PolishPrimary,
        checked = isTelemetryEnabled,
        onCheckedChange = { viewModel.setTelemetryEnabled(it) },
        testTag = "telemetry_toggle"
      )
    }

    // 4. Contact / Support
    item {
      Text(
        text = stringResource(id = R.string.settings_section_contact).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(top = 12.dp, bottom = 8.dp)
      )
    }

    item {
      val context = LocalContext.current
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_contact),
        description = stringResource(id = R.string.settings_desc_contact),
        icon = Icons.Default.Email,
        color = PolishPrimary,
        onClick = {
          val intent = android.content.Intent(android.content.Intent.ACTION_SENDTO).apply {
            data = android.net.Uri.parse("mailto:")
            putExtra(android.content.Intent.EXTRA_EMAIL, arrayOf("sergio.applications@gmail.com"))
            putExtra(android.content.Intent.EXTRA_SUBJECT, "BonsaiDroid Contact / Support")
          }
          try {
            context.startActivity(intent)
          } catch (e: Exception) {
            Toast.makeText(context, "No email client found", Toast.LENGTH_SHORT).show()
          }
        }
      )
    }
  }
}

@Composable
fun SettingsItemCard(
  title: String,
  description: String,
  icon: androidx.compose.ui.graphics.vector.ImageVector,
  color: Color,
  onClick: () -> Unit
) {
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.3f),
        shape = RoundedCornerShape(20.dp)
      )
      .clickable { onClick() },
    shape = RoundedCornerShape(20.dp),
    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f))
  ) {
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp),
      verticalAlignment = Alignment.CenterVertically
    ) {
      Box(
        modifier = Modifier
          .size(44.dp)
          .clip(RoundedCornerShape(12.dp))
          .background(color.copy(alpha = 0.12f)),
        contentAlignment = Alignment.Center
      ) {
        Icon(
          imageVector = icon,
          contentDescription = null,
          tint = color,
          modifier = Modifier.size(24.dp)
        )
      }

      Spacer(modifier = Modifier.width(16.dp))

      Column(
        modifier = Modifier.weight(1f)
      ) {
        Text(
          text = title,
          fontSize = 15.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface
        )
        Spacer(modifier = Modifier.height(2.dp))
        Text(
          text = description,
          fontSize = 12.sp,
          color = SoftGray
        )
      }

      Icon(
        imageVector = Icons.Default.ChevronRight,
        contentDescription = null,
        tint = SoftGray.copy(alpha = 0.6f),
        modifier = Modifier.size(20.dp)
      )
    }
  }
}

@Composable
fun SettingsToggleCard(
  title: String,
  description: String,
  icon: androidx.compose.ui.graphics.vector.ImageVector,
  color: Color,
  checked: Boolean,
  onCheckedChange: (Boolean) -> Unit,
  testTag: String = ""
) {
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.3f),
        shape = RoundedCornerShape(20.dp)
      )
      .clickable { onCheckedChange(!checked) }
      .testTag(testTag),
    shape = RoundedCornerShape(20.dp),
    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f))
  ) {
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp),
      verticalAlignment = Alignment.CenterVertically
    ) {
      Box(
        modifier = Modifier
          .size(44.dp)
          .clip(RoundedCornerShape(12.dp))
          .background(color.copy(alpha = 0.12f)),
        contentAlignment = Alignment.Center
      ) {
        Icon(
          imageVector = icon,
          contentDescription = null,
          tint = color,
          modifier = Modifier.size(24.dp)
        )
      }

      Spacer(modifier = Modifier.width(16.dp))

      Column(
        modifier = Modifier.weight(1f)
      ) {
        Text(
          text = title,
          fontSize = 15.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface
        )
        Spacer(modifier = Modifier.height(2.dp))
        Text(
          text = description,
          fontSize = 12.sp,
          color = SoftGray
        )
      }

      Switch(
        checked = checked,
        onCheckedChange = onCheckedChange,
        colors = SwitchDefaults.colors(
          checkedThumbColor = Color.White,
          checkedTrackColor = PolishPrimary,
          uncheckedThumbColor = SoftGray,
          uncheckedTrackColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f)
        )
      )
    }
  }
}

@Composable
fun ImportClipboardDialog(
  onDismiss: () -> Unit,
  onConfirm: (String) -> Unit
) {
  var jsonText by remember { mutableStateOf("") }

  Dialog(onDismissRequest = onDismiss) {
    Card(
      shape = RoundedCornerShape(28.dp),
      colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp)
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
      ) {
        Text(
          text = stringResource(id = R.string.dialog_import_clipboard_title),
          fontSize = 18.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface
        )

        Text(
          text = stringResource(id = R.string.dialog_import_clipboard_desc),
          fontSize = 13.sp,
          color = SoftGray
        )

        OutlinedTextField(
          value = jsonText,
          onValueChange = { jsonText = it },
          placeholder = { Text(stringResource(id = R.string.dialog_import_clipboard_placeholder), fontSize = 13.sp) },
          maxLines = 10,
          shape = RoundedCornerShape(12.dp),
          modifier = Modifier
            .fillMaxWidth()
            .height(180.dp),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.End,
          verticalAlignment = Alignment.CenterVertically
        ) {
          TextButton(onClick = onDismiss) {
            Text(stringResource(id = R.string.btn_cancel), color = SoftGray)
          }
          Spacer(modifier = Modifier.width(12.dp))
          Button(
            onClick = { onConfirm(jsonText) },
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
          ) {
            Text(stringResource(id = R.string.btn_import))
          }
        }
      }
    }
  }
}

// ---------------- UI COMPONENTS ----------------

@Composable
fun HeaderSection(
  title: String,
  subtitle: String
) {
  Column(
    modifier = Modifier
      .fillMaxWidth()
      .padding(start = 16.dp, end = 16.dp, top = 36.dp, bottom = 16.dp)
  ) {
    Text(
      text = title,
      fontSize = 32.sp,
      fontWeight = FontWeight.Normal,
      color = MaterialTheme.colorScheme.onBackground
    )
    Spacer(modifier = Modifier.height(2.dp))
    Text(
      text = subtitle,
      fontSize = 14.sp,
      fontWeight = FontWeight.Medium,
      color = SoftGray
    )
  }
}

@Composable
fun WeeklyProgressCard(
  tasksText: String,
  percentage: Int,
  onHelpClick: () -> Unit
) {
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .padding(horizontal = 16.dp, vertical = 8.dp),
    shape = RoundedCornerShape(28.dp),
    colors = CardDefaults.cardColors(
      containerColor = MaterialTheme.colorScheme.primaryContainer,
      contentColor = MaterialTheme.colorScheme.onPrimaryContainer
    ),
    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
  ) {
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .padding(20.dp),
      horizontalArrangement = Arrangement.SpaceBetween,
      verticalAlignment = Alignment.CenterVertically
    ) {
      Column(
        verticalArrangement = Arrangement.spacedBy(4.dp)
      ) {
        Text(
          text = stringResource(id = R.string.title_weekly_progress),
          fontSize = 11.sp,
          fontWeight = FontWeight.Bold,
          letterSpacing = 1.2.sp,
          color = MaterialTheme.colorScheme.onPrimaryContainer.copy(alpha = 0.7f)
        )
        Text(
          text = tasksText,
          fontSize = 26.sp,
          fontWeight = FontWeight.SemiBold
        )
      }

      // Elegant Circle display of progress metric with help click trigger
      Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(4.dp)
      ) {
        Box(
          modifier = Modifier
            .size(56.dp)
            .clip(CircleShape)
            .background(PolishPrimary)
            .clickable { onHelpClick() }
            .testTag("progress_percentage_circle"),
          contentAlignment = Alignment.Center
        ) {
          Text(
            text = "$percentage%",
            fontSize = 14.sp,
            fontWeight = FontWeight.Bold,
            color = Color.White
          )
        }

        IconButton(
          onClick = onHelpClick,
          modifier = Modifier
            .size(36.dp)
            .testTag("progress_percentage_help_btn")
        ) {
          Icon(
            imageVector = Icons.Default.HelpOutline,
            contentDescription = stringResource(id = R.string.accessibility_help_progress),
            tint = MaterialTheme.colorScheme.onPrimaryContainer.copy(alpha = 0.85f),
            modifier = Modifier.size(22.dp)
          )
        }
      }
    }
  }
}

@Composable
fun BottomNavItem(
  selected: Boolean,
  onClick: () -> Unit,
  icon: androidx.compose.ui.graphics.vector.ImageVector,
  label: String,
  testTag: String
) {
  Column(
    horizontalAlignment = Alignment.CenterHorizontally,
    verticalArrangement = Arrangement.Center,
    modifier = Modifier
      .clip(RoundedCornerShape(12.dp))
      .clickable { onClick() }
      .padding(vertical = 4.dp, horizontal = 8.dp)
      .testTag(testTag)
  ) {
    // Elegant pill shape background for active icon matching the HTML template
    Box(
      modifier = Modifier
        .width(64.dp)
        .height(32.dp)
        .clip(RoundedCornerShape(16.dp))
        .background(if (selected) PolishAccent else Color.Transparent),
      contentAlignment = Alignment.Center
    ) {
      Icon(
        imageVector = icon,
        contentDescription = label,
        tint = if (selected) PolishOnAccent else SoftGray,
        modifier = Modifier.size(24.dp)
      )
    }
    
    Spacer(modifier = Modifier.height(4.dp))
    
    Text(
      text = label,
      fontSize = 11.sp,
      fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
      color = if (selected) MaterialTheme.colorScheme.onBackground else SoftGray
    )
  }
}

@Composable
fun CustomChip(
  selected: Boolean,
  onClick: () -> Unit,
  label: String,
  icon: ImageVector? = null
) {
  Surface(
    shape = RoundedCornerShape(12.dp),
    color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f),
    border = BorderStroke(
      width = 1.dp,
      color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline.copy(alpha = 0.2f)
    ),
    modifier = Modifier
      .clickable { onClick() }
      .padding(vertical = 4.dp)
  ) {
    Row(
      verticalAlignment = Alignment.CenterVertically,
      modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
    ) {
      if (icon != null) {
        Icon(
          imageVector = icon,
          contentDescription = null,
          tint = if (selected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.primary,
          modifier = Modifier.size(16.dp)
        )
        Spacer(modifier = Modifier.width(6.dp))
      }
      Text(
        text = label,
        fontSize = 12.sp,
        fontWeight = if (selected) FontWeight.Bold else FontWeight.Normal,
        color = if (selected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.onSurfaceVariant
      )
    }
  }
}

@Composable
fun EmptyLogsState(
  hasPlants: Boolean,
  onAddPlantClick: () -> Unit,
  onAddLogClick: () -> Unit
) {
  Box(
    modifier = Modifier
      .fillMaxWidth()
      .fillMaxHeight(0.8f)
      .padding(24.dp),
    contentAlignment = Alignment.Center
  ) {
    Column(
      horizontalAlignment = Alignment.CenterHorizontally,
      verticalArrangement = Arrangement.Center
    ) {
      Text(
        text = "📝",
        fontSize = 64.sp,
        modifier = Modifier.padding(bottom = 16.dp)
      )
      Text(
        text = stringResource(id = R.string.empty_logs_title),
        fontSize = 18.sp,
        fontWeight = FontWeight.Bold,
        color = MaterialTheme.colorScheme.onBackground
      )
      Spacer(modifier = Modifier.height(8.dp))
      Text(
        text = if (hasPlants) {
          stringResource(id = R.string.empty_logs_desc_has_plants)
        } else {
          stringResource(id = R.string.empty_logs_desc_no_plants)
        },
        fontSize = 14.sp,
        color = SoftGray,
        textAlign = TextAlign.Center,
        modifier = Modifier.padding(horizontal = 16.dp)
      )
      Spacer(modifier = Modifier.height(24.dp))
      if (hasPlants) {
        Button(
          onClick = onAddLogClick,
          shape = RoundedCornerShape(12.dp),
          colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
        ) {
          Icon(Icons.Default.Assignment, contentDescription = null)
          Spacer(modifier = Modifier.width(8.dp))
          Text(stringResource(id = R.string.btn_register_first_job))
        }
      } else {
        Button(
          onClick = onAddPlantClick,
          shape = RoundedCornerShape(12.dp),
          colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
        ) {
          Icon(Icons.Default.Add, contentDescription = null)
          Spacer(modifier = Modifier.width(8.dp))
          Text(stringResource(id = R.string.btn_add_first_plant))
        }
      }
    }
  }
}

@Composable
fun EmptyPlantsState(
  onAddClick: () -> Unit
) {
  Box(
    modifier = Modifier
      .fillMaxWidth()
      .fillMaxHeight(0.8f)
      .padding(24.dp),
    contentAlignment = Alignment.Center
  ) {
    Column(
      horizontalAlignment = Alignment.CenterHorizontally,
      verticalArrangement = Arrangement.Center
    ) {
      Text(
        text = "🪴",
        fontSize = 64.sp,
        modifier = Modifier.padding(bottom = 16.dp)
      )
      Text(
        text = stringResource(id = R.string.empty_plants_title),
        fontSize = 18.sp,
        fontWeight = FontWeight.Bold,
        color = MaterialTheme.colorScheme.onBackground
      )
      Spacer(modifier = Modifier.height(8.dp))
      Text(
        text = stringResource(id = R.string.empty_plants_desc),
        fontSize = 14.sp,
        color = SoftGray,
        textAlign = TextAlign.Center,
        modifier = Modifier.padding(horizontal = 16.dp)
      )
      Spacer(modifier = Modifier.height(24.dp))
      Button(
        onClick = onAddClick,
        shape = RoundedCornerShape(12.dp),
        colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
      ) {
        Icon(Icons.Default.Add, contentDescription = null)
        Spacer(modifier = Modifier.width(8.dp))
        Text(stringResource(id = R.string.btn_add_plant))
      }
    }
  }
}

@Composable
fun WorkLogCard(
  log: PlantWorkLog,
  onDelete: () -> Unit,
  onEdit: (() -> Unit)? = null
) {
  val context = LocalContext.current
  val taskEnum = remember(log.taskType) { WorkTaskType.fromString(log.taskType) }
  val taskDisplayName = taskEnum.getDisplayName()

  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.4f),
        shape = RoundedCornerShape(24.dp)
      )
      .testTag("log_card_${log.id}"),
    shape = RoundedCornerShape(24.dp),
    colors = CardDefaults.cardColors(
      containerColor = MaterialTheme.colorScheme.surfaceVariant
    ),
    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
  ) {
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp),
      verticalAlignment = Alignment.Top
    ) {
      // Circle badge representing log category
      Box(
        modifier = Modifier
          .size(44.dp)
          .clip(RoundedCornerShape(12.dp))
          .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.15f)),
        contentAlignment = Alignment.Center
      ) {
        Icon(
          imageVector = taskEnum.icon,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.primary,
          modifier = Modifier.size(24.dp)
        )
      }

      Spacer(modifier = Modifier.width(12.dp))

      Column(
        modifier = Modifier.weight(1f)
      ) {
        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.SpaceBetween,
          verticalAlignment = Alignment.CenterVertically
        ) {
          Text(
            text = log.plantName,
            fontSize = 15.sp,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface
          )
          
          val formattedDate = remember(log.workDate, context) {
            val now = Calendar.getInstance()
            val logCal = Calendar.getInstance().apply { timeInMillis = log.workDate }
            val isToday = now.get(Calendar.YEAR) == logCal.get(Calendar.YEAR) &&
                now.get(Calendar.DAY_OF_YEAR) == logCal.get(Calendar.DAY_OF_YEAR)
            val isYesterday = now.get(Calendar.YEAR) == logCal.get(Calendar.YEAR) &&
                now.get(Calendar.DAY_OF_YEAR) - logCal.get(Calendar.DAY_OF_YEAR) == 1

            if (isToday) context.getString(R.string.date_today)
            else if (isYesterday) context.getString(R.string.date_yesterday)
            else SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(log.workDate))
          }

          // Custom Pill shape for the date
          Box(
            modifier = Modifier
              .clip(RoundedCornerShape(100.dp))
              .background(MaterialTheme.colorScheme.primaryContainer)
              .padding(horizontal = 8.dp, vertical = 3.dp)
          ) {
            Text(
              text = formattedDate,
              fontSize = 10.sp,
              fontWeight = FontWeight.Bold,
              color = MaterialTheme.colorScheme.onPrimaryContainer
            )
          }
        }

        Spacer(modifier = Modifier.height(2.dp))

        Row(
          verticalAlignment = Alignment.CenterVertically,
          modifier = Modifier.fillMaxWidth()
        ) {
          Text(
            text = taskDisplayName,
            fontSize = 11.sp,
            color = taskEnum.color,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier
              .clip(RoundedCornerShape(4.dp))
              .background(taskEnum.color.copy(alpha = 0.08f))
              .padding(horizontal = 6.dp, vertical = 2.dp)
          )
          Spacer(modifier = Modifier.width(8.dp))
          
          // Small health stars rating
          Row {
            repeat(5) { index ->
              Icon(
                imageVector = if (index < log.rating) Icons.Filled.Star else Icons.Outlined.Star,
                contentDescription = null,
                tint = if (index < log.rating) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.2f),
                modifier = Modifier.size(11.dp)
              )
            }
          }
        }

        if (log.notes.isNotEmpty()) {
          Spacer(modifier = Modifier.height(8.dp))
          Text(
            text = log.notes,
            fontSize = 13.sp,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.8f)
          )
        }
      }

      Spacer(modifier = Modifier.width(4.dp))

      Row {
        if (onEdit != null) {
          IconButton(
            onClick = onEdit,
            modifier = Modifier.size(32.dp)
          ) {
            Icon(
              imageVector = Icons.Default.Edit,
              contentDescription = stringResource(id = R.string.btn_edit),
              tint = PolishPrimary,
              modifier = Modifier.size(18.dp)
            )
          }
        }

        IconButton(
          onClick = onDelete,
          modifier = Modifier.size(32.dp)
        ) {
          Icon(
            imageVector = Icons.Default.Delete,
            contentDescription = stringResource(id = R.string.accessibility_delete_log),
            tint = MaterialTheme.colorScheme.error.copy(alpha = 0.7f),
            modifier = Modifier.size(18.dp)
          )
        }
      }
    }
  }
}

@Composable
fun PlantCard(
  plant: Plant,
  onDelete: () -> Unit,
  onFilter: () -> Unit,
  onQuickAction: (String) -> Unit,
  onAddCustomLog: () -> Unit,
  onViewPhotos: () -> Unit,
  onOpenDetail: () -> Unit
) {
  val context = LocalContext.current
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.4f),
        shape = RoundedCornerShape(24.dp)
      )
      .clickable { onOpenDetail() }
      .testTag("plant_card_${plant.id}"),
    shape = RoundedCornerShape(24.dp),
    colors = CardDefaults.cardColors(
      containerColor = MaterialTheme.colorScheme.surfaceVariant
    ),
    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
  ) {
    Column(
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp)
    ) {
      Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier.fillMaxWidth()
      ) {
        // Plant profile image or emoji badge
        if (!plant.profileImageUri.isNullOrEmpty()) {
          AsyncImage(
            model = plant.profileImageUri,
            contentDescription = plant.name,
            contentScale = androidx.compose.ui.layout.ContentScale.Crop,
            modifier = Modifier
              .size(54.dp)
              .clip(RoundedCornerShape(16.dp))
              .border(1.5.dp, PolishPrimary, RoundedCornerShape(16.dp))
          )
        } else {
          Box(
            modifier = Modifier
              .size(54.dp)
              .clip(RoundedCornerShape(16.dp))
              .background(MaterialTheme.colorScheme.primaryContainer),
            contentAlignment = Alignment.Center
          ) {
            Icon(
              imageVector = getPlantVectorIcon(plant.emoji),
              contentDescription = null,
              tint = MaterialTheme.colorScheme.onPrimaryContainer,
              modifier = Modifier.size(30.dp)
            )
          }
        }

        Spacer(modifier = Modifier.width(14.dp))

        Column(
          modifier = Modifier.weight(1f)
        ) {
          Text(
            text = plant.name,
            fontSize = 16.sp,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
          )
          
          Text(
            text = getLocalizedSpeciesName(plant.type).ifBlank { stringResource(id = R.string.plant_no_type) },
            fontSize = 13.sp,
            color = SoftGray,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
          )

          Spacer(modifier = Modifier.height(4.dp))

          Column(
            verticalArrangement = Arrangement.spacedBy(2.dp)
          ) {
            Row(
              verticalAlignment = Alignment.CenterVertically
            ) {
              Icon(
                imageVector = Icons.Default.Place,
                contentDescription = null,
                tint = PolishPrimary,
                modifier = Modifier.size(13.dp)
              )
              Spacer(modifier = Modifier.width(3.dp))
              Text(
                text = plant.location.ifBlank { stringResource(id = R.string.plant_no_location) },
                fontSize = 12.sp,
                color = SoftGray
              )
            }

            Row(
              verticalAlignment = Alignment.CenterVertically
            ) {
              Icon(
                imageVector = Icons.Default.CalendarToday,
                contentDescription = null,
                tint = PolishPrimary,
                modifier = Modifier.size(12.dp)
              )
              Spacer(modifier = Modifier.width(4.dp))
              val acquiredDateStr = remember(plant.acquiredDate) {
                SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(plant.acquiredDate))
              }
              Text(
                text = stringResource(id = R.string.plant_acquired_date_format, acquiredDateStr),
                fontSize = 12.sp,
                color = SoftGray
              )
            }
          }
        }

        Column(
          horizontalAlignment = Alignment.End,
          verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
          IconButton(
            onClick = onDelete,
            modifier = Modifier.size(32.dp)
          ) {
            Icon(
              imageVector = Icons.Default.Delete,
              contentDescription = stringResource(id = R.string.accessibility_delete_plant),
              tint = MaterialTheme.colorScheme.error.copy(alpha = 0.7f),
              modifier = Modifier.size(18.dp)
            )
          }

          IconButton(
            onClick = onFilter,
            modifier = Modifier.size(32.dp)
          ) {
            Icon(
              imageVector = Icons.Default.FilterList,
              contentDescription = stringResource(id = R.string.accessibility_view_history),
              tint = PolishPrimary,
              modifier = Modifier.size(18.dp)
            )
          }
        }
      }

      if (plant.notes.isNotEmpty()) {
        Spacer(modifier = Modifier.height(12.dp))
        Text(
          text = plant.notes,
          fontSize = 13.sp,
          color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.8f),
          modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(12.dp))
            .background(MaterialTheme.colorScheme.surface.copy(alpha = 0.5f))
            .padding(10.dp)
        )
      }

      Spacer(modifier = Modifier.height(12.dp))
      HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.15f))
      Spacer(modifier = Modifier.height(10.dp))

      // Quick logs bar styled perfectly
      Text(
        text = stringResource(id = R.string.title_quick_register),
        fontSize = 10.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 1.sp,
        color = SoftGray,
        modifier = Modifier.padding(bottom = 6.dp)
      )

      Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
      ) {
        // Quick Action buttons
        Row(
          horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
          QuickActionButton(icon = WorkTaskType.WATERING.icon, onClick = { onQuickAction(WorkTaskType.WATERING.getDisplayName(context)) }, bgTint = MaterialTheme.colorScheme.primary)
          QuickActionButton(icon = WorkTaskType.FERTILIZING.icon, onClick = { onQuickAction(WorkTaskType.FERTILIZING.getDisplayName(context)) }, bgTint = MaterialTheme.colorScheme.primary)
          QuickActionButton(icon = WorkTaskType.PRUNING.icon, onClick = { onQuickAction(WorkTaskType.PRUNING.getDisplayName(context)) }, bgTint = MaterialTheme.colorScheme.primary)
        }

        Row(
          horizontalArrangement = Arrangement.spacedBy(4.dp),
          verticalAlignment = Alignment.CenterVertically
        ) {
          // Ver Ficha Completa / Detail Screen Button
          Button(
            onClick = onOpenDetail,
            contentPadding = PaddingValues(horizontal = 10.dp, vertical = 4.dp),
            shape = RoundedCornerShape(10.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
            modifier = Modifier.testTag("open_detail_button_${plant.id}")
          ) {
            Icon(Icons.Default.Info, contentDescription = null, modifier = Modifier.size(14.dp))
            Spacer(modifier = Modifier.width(4.dp))
            Text(stringResource(id = R.string.view_details), fontSize = 11.sp, fontWeight = FontWeight.Bold)
          }
        }
      }
    }
  }
}

@Composable
fun QuickActionButton(
  icon: ImageVector,
  onClick: () -> Unit,
  bgTint: Color
) {
  Box(
    modifier = Modifier
      .size(38.dp)
      .clip(CircleShape)
      .background(bgTint.copy(alpha = 0.15f))
      .clickable { onClick() },
    contentAlignment = Alignment.Center
  ) {
    Icon(
      imageVector = icon,
      contentDescription = null,
      tint = bgTint,
      modifier = Modifier.size(20.dp)
    )
  }
}

@Composable
fun SpeciesPickerDialog(
  onDismiss: () -> Unit,
  onSelect: (BonsaiSpecies) -> Unit
) {
  var searchQuery by remember { mutableStateOf("") }
  val context = LocalContext.current
  val filteredSpecies = remember(searchQuery, context) {
    if (searchQuery.isBlank()) {
      BonsaiSpeciesRegistry.speciesList
    } else {
      BonsaiSpeciesRegistry.speciesList.filter {
        context.getString(it.nameRes).contains(searchQuery, ignoreCase = true) ||
        it.commonName.contains(searchQuery, ignoreCase = true) ||
        it.scientificName.contains(searchQuery, ignoreCase = true)
      }
    }
  }

  Dialog(onDismissRequest = onDismiss) {
    Card(
      shape = RoundedCornerShape(24.dp),
      colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
      modifier = Modifier
        .fillMaxWidth()
        .heightIn(max = 500.dp)
        .padding(16.dp)
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
      ) {
        Text(
          text = stringResource(id = R.string.species_picker_title),
          fontSize = 18.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface
        )

        OutlinedTextField(
          value = searchQuery,
          onValueChange = { searchQuery = it },
          placeholder = { Text(stringResource(id = R.string.species_picker_search)) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          leadingIcon = { Icon(Icons.Default.Search, contentDescription = null) },
          trailingIcon = {
            if (searchQuery.isNotEmpty()) {
              IconButton(onClick = { searchQuery = "" }) {
                Icon(Icons.Default.Clear, contentDescription = stringResource(id = R.string.species_picker_clear))
              }
            }
          }
        )

        LazyColumn(
          modifier = Modifier
            .weight(1f)
            .fillMaxWidth(),
          verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
          items(filteredSpecies) { species ->
            Column(
              modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(8.dp))
                .clickable {
                  onSelect(species)
                  onDismiss()
                }
                .padding(vertical = 10.dp, horizontal = 12.dp)
            ) {
              Text(
                text = stringResource(id = species.nameRes),
                fontSize = 15.sp,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface
              )
              Text(
                text = species.scientificName,
                fontSize = 12.sp,
                fontStyle = androidx.compose.ui.text.font.FontStyle.Italic,
                color = SoftGray
              )
            }
          }
          if (filteredSpecies.isEmpty()) {
            item {
              Box(
                modifier = Modifier
                  .fillMaxWidth()
                  .padding(24.dp),
                contentAlignment = Alignment.Center
              ) {
                Text(
                  text = stringResource(id = R.string.species_picker_empty),
                  color = SoftGray,
                  fontSize = 14.sp
                )
              }
            }
          }
        }

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.End
        ) {
          TextButton(onClick = onDismiss) {
            Text(stringResource(id = R.string.btn_cancel))
          }
        }
      }
    }
  }
}

// ---------------- DIALOGS IMPLEMENTATION ----------------

@Composable
fun AddPlantDialog(
  onDismiss: () -> Unit,
  onConfirm: (String, String, String, String, Long, String) -> Unit
) {
  val context = LocalContext.current
  var name by remember { mutableStateOf("") }
  var type by remember { mutableStateOf("") }
  var location by remember { mutableStateOf("") }
  var acquiredDate by remember { mutableLongStateOf(System.currentTimeMillis()) }
  var notes by remember { mutableStateOf("") }
  var showSpeciesPicker by remember { mutableStateOf(false) }
  var showDatePicker by remember { mutableStateOf(false) }

  val acquiredDateText = remember(acquiredDate) {
    SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(acquiredDate))
  }

  Dialog(onDismissRequest = onDismiss) {
    Card(
      shape = RoundedCornerShape(28.dp),
      colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp)
        .testTag("add_plant_dialog")
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
      ) {
        Text(
          text = stringResource(id = R.string.dialog_add_plant_title),
          fontSize = 20.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface,
          modifier = Modifier.padding(bottom = 4.dp)
        )

        OutlinedTextField(
          value = name,
          onValueChange = { name = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_name_label), fontSize = 13.sp) },
          placeholder = { Text(stringResource(id = R.string.dialog_add_plant_name_placeholder)) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier
            .fillMaxWidth()
            .testTag("input_plant_name"),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        OutlinedTextField(
          value = type,
          onValueChange = { type = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_type_label), fontSize = 13.sp) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          trailingIcon = {
            IconButton(onClick = { showSpeciesPicker = true }) {
              Icon(
                imageVector = Icons.Default.List,
                contentDescription = stringResource(id = R.string.accessibility_select_species),
                tint = PolishPrimary
              )
            }
          },
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        if (showSpeciesPicker) {
          SpeciesPickerDialog(
            onDismiss = { showSpeciesPicker = false },
            onSelect = { selected ->
              type = selected.commonName
            }
          )
        }

        OutlinedTextField(
          value = location,
          onValueChange = { location = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_location_label), fontSize = 13.sp) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        Box(
          modifier = Modifier
            .fillMaxWidth()
            .clickable { showDatePicker = true }
        ) {
          OutlinedTextField(
            value = acquiredDateText,
            onValueChange = {},
            readOnly = true,
            enabled = false,
            label = { Text(stringResource(id = R.string.dialog_add_plant_acquired_date_label), fontSize = 13.sp) },
            leadingIcon = { Icon(Icons.Default.CalendarToday, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(18.dp)) },
            singleLine = true,
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier.fillMaxWidth(),
            colors = OutlinedTextFieldDefaults.colors(
              disabledTextColor = MaterialTheme.colorScheme.onSurface,
              disabledBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f),
              disabledLabelColor = MaterialTheme.colorScheme.onSurfaceVariant,
              disabledLeadingIconColor = MaterialTheme.colorScheme.primary
            )
          )
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = acquiredDate,
            onDateSelected = { acquiredDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_notes_label), fontSize = 13.sp) },
          maxLines = 3,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        Spacer(modifier = Modifier.height(8.dp))

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.End,
          verticalAlignment = Alignment.CenterVertically
        ) {
          TextButton(onClick = onDismiss) {
            Text(stringResource(id = R.string.btn_cancel), color = SoftGray)
          }
          Spacer(modifier = Modifier.width(12.dp))
          Button(
            onClick = {
              if (name.isNotBlank()) {
                onConfirm(name, type, location, "🪴", acquiredDate, notes)
              }
            },
            enabled = name.isNotBlank(),
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
          ) {
            Text(stringResource(id = R.string.btn_save_plant))
          }
        }
      }
    }
  }
}

@Composable
fun AddLogDialog(
  plants: List<Plant>,
  preselectedPlant: Plant?,
  onDismiss: () -> Unit,
  onConfirm: (List<Plant>, String, String, Int, Long) -> Unit
) {
  var selectedPlantIds by remember {
    mutableStateOf(
      if (preselectedPlant != null) setOf(preselectedPlant.id)
      else if (plants.isNotEmpty()) setOf(plants.first().id)
      else emptySet()
    )
  }
  var selectedTaskEnum by remember { mutableStateOf(WorkTaskType.WATERING) }
  var workDate by remember { mutableLongStateOf(System.currentTimeMillis()) }
  var notes by remember { mutableStateOf("") }
  var rating by remember { mutableIntStateOf(5) } // Star health level
  val context = LocalContext.current
  var showDatePicker by remember { mutableStateOf(false) }

  val workDateText = remember(workDate) {
    SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(workDate))
  }

  Dialog(onDismissRequest = onDismiss) {
    Card(
      shape = RoundedCornerShape(28.dp),
      colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp)
        .testTag("add_log_dialog")
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
      ) {
        Text(
          text = stringResource(id = R.string.dialog_add_log_title),
          fontSize = 20.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface,
          modifier = Modifier.padding(bottom = 4.dp)
        )

        // 1. Plant Selector (Multi-selection)
        Column {
          Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
          ) {
            Text(
              text = stringResource(id = R.string.dialog_add_log_plants_label),
              fontSize = 12.sp,
              color = SoftGray,
              fontWeight = FontWeight.SemiBold
            )
            val allSelected = selectedPlantIds.size == plants.size && plants.isNotEmpty()
            TextButton(
              onClick = {
                selectedPlantIds = if (allSelected) emptySet() else plants.map { it.id }.toSet()
              },
              contentPadding = PaddingValues(horizontal = 4.dp, vertical = 0.dp)
            ) {
              Text(
                text = if (allSelected) 
                  stringResource(id = R.string.dialog_add_log_deselect_all) 
                else 
                  stringResource(id = R.string.dialog_add_log_select_all, plants.size),
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold,
                color = PolishPrimary
              )
            }
          }

          Spacer(modifier = Modifier.height(4.dp))

          Card(
            shape = RoundedCornerShape(12.dp),
            colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f)),
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)),
            modifier = Modifier.fillMaxWidth()
          ) {
            LazyColumn(
              modifier = Modifier
                .fillMaxWidth()
                .heightIn(max = 130.dp)
                .padding(vertical = 4.dp),
              verticalArrangement = Arrangement.spacedBy(2.dp)
            ) {
              items(plants) { plant ->
                val isChecked = plant.id in selectedPlantIds
                Row(
                  verticalAlignment = Alignment.CenterVertically,
                  modifier = Modifier
                    .fillMaxWidth()
                    .clickable {
                      selectedPlantIds = if (isChecked) {
                        selectedPlantIds - plant.id
                      } else {
                        selectedPlantIds + plant.id
                      }
                    }
                    .padding(horizontal = 12.dp, vertical = 6.dp)
                ) {
                  Checkbox(
                    checked = isChecked,
                    onCheckedChange = { checked ->
                      selectedPlantIds = if (checked == true) {
                        selectedPlantIds + plant.id
                      } else {
                        selectedPlantIds - plant.id
                      }
                    },
                    colors = CheckboxDefaults.colors(checkedColor = MaterialTheme.colorScheme.primary),
                    modifier = Modifier.size(20.dp)
                  )
                  Spacer(modifier = Modifier.width(10.dp))
                  Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.weight(1f)
                  ) {
                    Icon(
                      imageVector = getPlantVectorIcon(plant.emoji),
                      contentDescription = null,
                      tint = MaterialTheme.colorScheme.primary,
                      modifier = Modifier.size(16.dp)
                    )
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                      text = plant.name,
                      fontSize = 13.sp,
                      fontWeight = if (isChecked) FontWeight.Bold else FontWeight.Normal,
                      color = MaterialTheme.colorScheme.onSurface
                    )
                  }
                  if (plant.type.isNotBlank()) {
                    Text(
                      text = getLocalizedSpeciesName(plant.type),
                      fontSize = 11.sp,
                      color = SoftGray
                    )
                  }
                }
              }
            }
          }
        }

        // 2. Task Selector
        Column {
          Text(
            text = stringResource(id = R.string.dialog_add_log_type_label),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.padding(bottom = 6.dp)
          )
          
          LazyRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.fillMaxWidth()
          ) {
            items(WorkTaskType.entries) { taskEnum ->
              val isSelected = taskEnum == selectedTaskEnum
              Surface(
                shape = RoundedCornerShape(12.dp),
                color = if (isSelected) MaterialTheme.colorScheme.primaryContainer else Color.Transparent,
                border = BorderStroke(
                  width = 1.dp,
                  color = if (isSelected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)
                ),
                modifier = Modifier
                  .clickable { selectedTaskEnum = taskEnum }
                  .padding(vertical = 4.dp)
              ) {
                Row(
                  verticalAlignment = Alignment.CenterVertically,
                  modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
                ) {
                  Icon(
                    imageVector = taskEnum.icon,
                    contentDescription = null,
                    tint = if (isSelected) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.primary,
                    modifier = Modifier.size(16.dp)
                  )
                  Spacer(modifier = Modifier.width(6.dp))
                  Text(
                    text = taskEnum.getDisplayName(),
                    fontSize = 13.sp,
                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                    color = if (isSelected) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.onSurface
                  )
                }
              }
            }
          }
        }

        // 3. Work Date Input
        Box(
          modifier = Modifier
            .fillMaxWidth()
            .clickable { showDatePicker = true }
        ) {
          OutlinedTextField(
            value = workDateText,
            onValueChange = {},
            readOnly = true,
            enabled = false,
            label = { Text(stringResource(id = R.string.dialog_add_log_date_label), fontSize = 13.sp) },
            leadingIcon = {
              Icon(
                imageVector = Icons.Default.CalendarToday,
                contentDescription = null,
                tint = PolishPrimary,
                modifier = Modifier.size(18.dp)
              )
            },
            singleLine = true,
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier.fillMaxWidth(),
            colors = OutlinedTextFieldDefaults.colors(
              disabledTextColor = MaterialTheme.colorScheme.onSurface,
              disabledBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f),
              disabledLabelColor = MaterialTheme.colorScheme.onSurfaceVariant,
              disabledLeadingIconColor = PolishPrimary
            )
          )
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = workDate,
            onDateSelected = { workDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        // 4. Health rating selector
        Column {
          Text(
            text = stringResource(id = R.string.dialog_add_log_health_label),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.padding(bottom = 4.dp)
          )

          Row(
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalAlignment = Alignment.CenterVertically
          ) {
            repeat(5) { index ->
              val starValue = index + 1
              val isSelected = starValue <= rating
              IconButton(
                onClick = { rating = starValue },
                modifier = Modifier.size(36.dp)
              ) {
                Icon(
                  imageVector = if (isSelected) Icons.Filled.Star else Icons.Outlined.Star,
                  contentDescription = stringResource(id = R.string.accessibility_star_rating, starValue),
                  tint = if (isSelected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.4f),
                  modifier = Modifier.size(28.dp)
                )
              }
            }
          }
        }

        // 5. Notes Input
        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_log_notes_label), fontSize = 13.sp) },
          placeholder = { Text(stringResource(id = R.string.dialog_add_log_notes_placeholder)) },
          maxLines = 3,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        Spacer(modifier = Modifier.height(8.dp))

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.End,
          verticalAlignment = Alignment.CenterVertically
        ) {
          TextButton(onClick = onDismiss) {
            Text(stringResource(id = R.string.btn_cancel), color = SoftGray)
          }
          Spacer(modifier = Modifier.width(12.dp))
          Button(
            onClick = {
              val selectedPlants = plants.filter { it.id in selectedPlantIds }
              if (selectedPlants.isNotEmpty()) {
                onConfirm(selectedPlants, selectedTaskEnum.getDisplayNameWithEmoji(context), notes, rating, workDate)
              }
            },
            enabled = selectedPlantIds.isNotEmpty(),
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
          ) {
            Text(stringResource(id = R.string.btn_register))
          }
        }
      }
    }
  }
}

@Composable
fun AddPhotoDialog(
  onDismiss: () -> Unit,
  onConfirm: (String, String, Long) -> Unit
) {
  EnsureActivityResultRegistryOwner {
    AddPhotoDialogContent(
      onDismiss = onDismiss,
      onConfirm = onConfirm
    )
  }
}

@Composable
private fun AddPhotoDialogContent(
  onDismiss: () -> Unit,
  onConfirm: (String, String, Long) -> Unit
) {
  val context = LocalContext.current
  var notes by remember { mutableStateOf("") }
  var selectedImageUri by remember { mutableStateOf<String?>(null) }
  var addedDate by remember { mutableLongStateOf(System.currentTimeMillis()) }
  var showDatePicker by remember { mutableStateOf(false) }

  LaunchedEffect(selectedImageUri) {
    selectedImageUri?.let { uri ->
      val internalDate = getPhotoInternalDate(context, uri)
      if (internalDate != null) {
        addedDate = internalDate
      } else {
        addedDate = System.currentTimeMillis()
      }
    }
  }

  val pickVisualMediaLauncher = rememberLauncherForActivityResult(
    contract = ActivityResultContracts.PickVisualMedia()
  ) { uri ->
    uri?.let { selectedImageUri = it.toString() }
  }

  val takePictureLauncher = rememberLauncherForActivityResult(
    contract = ActivityResultContracts.TakePicturePreview()
  ) { bitmap ->
    bitmap?.let {
      try {
        val file = java.io.File(context.cacheDir, "bonsai_evolution_${System.currentTimeMillis()}.png")
        val out = java.io.FileOutputStream(file)
        bitmap.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, out)
        out.flush()
        out.close()
        selectedImageUri = file.toURI().toString()
      } catch (e: Exception) {
        Toast.makeText(context, "Error al guardar foto: ${e.localizedMessage}", Toast.LENGTH_SHORT).show()
      }
    }
  }

  // Preloaded template pictures as offline options
  val presets = remember {
    listOf(
      "android.resource://${context.packageName}/drawable/img_plant_hero_1784577546209",
      "android.resource://${context.packageName}/drawable/img_plant_icon_1784577565211"
    )
  }

  Dialog(onDismissRequest = onDismiss) {
    Card(
      shape = RoundedCornerShape(28.dp),
      colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp)
        .testTag("add_photo_dialog")
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(24.dp)
          .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(14.dp)
      ) {
        Text(
          text = stringResource(id = R.string.dialog_add_photo_title),
          fontSize = 20.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface
        )

        // Photo preview
        if (selectedImageUri != null) {
          Box(
            modifier = Modifier
              .fillMaxWidth()
              .height(180.dp)
              .clip(RoundedCornerShape(12.dp))
              .border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(12.dp))
          ) {
            AsyncImage(
              model = selectedImageUri,
              contentDescription = stringResource(id = R.string.accessibility_photo_preview),
              modifier = Modifier.fillMaxSize(),
              contentScale = androidx.compose.ui.layout.ContentScale.Crop
            )
            IconButton(
              onClick = { selectedImageUri = null },
              modifier = Modifier
                .align(Alignment.TopEnd)
                .padding(8.dp)
                .background(Color.Black.copy(alpha = 0.5f), CircleShape)
                .size(28.dp)
            ) {
              Icon(Icons.Default.Close, contentDescription = stringResource(id = R.string.accessibility_delete), tint = Color.White, modifier = Modifier.size(16.dp))
            }
          }
        } else {
          // Photo picking triggers
          Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
          ) {
            Button(
              onClick = {
                pickVisualMediaLauncher.launch(
                  androidx.activity.result.PickVisualMediaRequest(
                    ActivityResultContracts.PickVisualMedia.ImageOnly
                  )
                )
              },
              shape = RoundedCornerShape(12.dp),
              modifier = Modifier.weight(1f),
              colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.secondary),
              contentPadding = PaddingValues(horizontal = 8.dp, vertical = 8.dp)
            ) {
              Icon(Icons.Default.PhotoLibrary, contentDescription = null, modifier = Modifier.size(16.dp))
              Spacer(modifier = Modifier.width(4.dp))
              Text(stringResource(id = R.string.dialog_add_photo_btn_select), fontSize = 11.sp, maxLines = 1)
            }

            Button(
              onClick = { takePictureLauncher.launch(null) },
              shape = RoundedCornerShape(12.dp),
              modifier = Modifier.weight(1f),
              colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.secondary),
              contentPadding = PaddingValues(horizontal = 8.dp, vertical = 8.dp)
            ) {
              Icon(Icons.Default.CameraAlt, contentDescription = null, modifier = Modifier.size(16.dp))
              Spacer(modifier = Modifier.width(4.dp))
              Text(stringResource(id = R.string.dialog_add_photo_btn_camera), fontSize = 11.sp, maxLines = 1)
            }
          }

          // Template pre-loader
          Text(
            text = stringResource(id = R.string.dialog_add_photo_option_or),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.Medium
          )

          Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
          ) {
            presets.forEachIndexed { idx, preset ->
              Box(
                modifier = Modifier
                  .size(64.dp)
                  .clip(RoundedCornerShape(12.dp))
                  .border(2.dp, if (selectedImageUri == preset) PolishPrimary else Color.Transparent, RoundedCornerShape(12.dp))
                  .clickable { selectedImageUri = preset }
              ) {
                AsyncImage(
                  model = preset,
                  contentDescription = stringResource(id = R.string.accessibility_preset_photo, idx + 1),
                  modifier = Modifier.fillMaxSize(),
                  contentScale = androidx.compose.ui.layout.ContentScale.Crop
                )
              }
            }
          }
        }

        // Date selection
        OutlinedButton(
          onClick = { showDatePicker = true },
          modifier = Modifier.fillMaxWidth(),
          shape = RoundedCornerShape(12.dp),
          colors = ButtonDefaults.outlinedButtonColors(contentColor = PolishPrimary)
        ) {
          val dateStr = SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(addedDate))
          Icon(Icons.Default.CalendarToday, contentDescription = null, modifier = Modifier.size(16.dp))
          Spacer(modifier = Modifier.width(8.dp))
          Text(text = stringResource(id = R.string.dialog_add_photo_date_label, dateStr), fontSize = 13.sp)
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = addedDate,
            onDateSelected = { addedDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        // Evolution Note caption
        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_photo_notes_label), fontSize = 13.sp) },
          placeholder = { Text(stringResource(id = R.string.dialog_add_photo_notes_placeholder)) },
          maxLines = 3,
          shape = RoundedCornerShape(12.dp),
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        // Actions footer
        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.End,
          verticalAlignment = Alignment.CenterVertically
        ) {
          TextButton(onClick = onDismiss) {
            Text(stringResource(id = R.string.btn_cancel), color = SoftGray)
          }
          Spacer(modifier = Modifier.width(12.dp))
          Button(
            onClick = {
              selectedImageUri?.let { uri ->
                onConfirm(uri, notes, addedDate)
              }
            },
            enabled = selectedImageUri != null,
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary)
          ) {
            Text(stringResource(id = R.string.btn_register))
          }
        }
      }
    }
  }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PlantDetailDialog(
  plant: Plant,
  viewModel: PlantViewModel,
  onDismiss: () -> Unit,
  onDeletePlant: (Plant) -> Unit
) {
  val context = LocalContext.current
  var selectedTab by remember { mutableIntStateOf(0) } // 0 = Resumen, 1 = Cronología, 2 = Fotos
  
  var showEditPlantDialog by remember { mutableStateOf(false) }
  var showChangeProfilePhotoDialog by remember { mutableStateOf(false) }
  var editingLog by remember { mutableStateOf<PlantWorkLog?>(null) }
  var editingPhoto by remember { mutableStateOf<PlantPhoto?>(null) }
  var showAddPhotoDialog by remember { mutableStateOf(false) }
  var showAddLogDialog by remember { mutableStateOf(false) }
  
  var logToDelete by remember { mutableStateOf<PlantWorkLog?>(null) }
  var photoToDelete by remember { mutableStateOf<PlantPhoto?>(null) }

  val plantLogs by viewModel.allWorkLogs.collectAsStateWithLifecycle()
  val filteredLogs = remember(plantLogs, plant.id) {
    plantLogs.filter { it.plantId == plant.id }
  }
  val plantPhotos by viewModel.getPhotosForPlant(plant.id).collectAsStateWithLifecycle(initialValue = emptyList())
  val appLanguage by viewModel.appLanguage.collectAsStateWithLifecycle()
  val localizedContext = remember(appLanguage, context) {
    getLocalizedContext(context, appLanguage)
  }

  Dialog(
    onDismissRequest = onDismiss,
    properties = androidx.compose.ui.window.DialogProperties(usePlatformDefaultWidth = false)
  ) {
    CompositionLocalProvider(
      LocalContext provides localizedContext,
      LocalConfiguration provides localizedContext.resources.configuration
    ) {
      Surface(
        modifier = Modifier
          .fillMaxSize()
          .testTag("plant_detail_screen"),
        color = MaterialTheme.colorScheme.background
      ) {
      Scaffold(
        topBar = {
          TopAppBar(
            title = {
              Row(verticalAlignment = Alignment.CenterVertically) {
                if (!plant.profileImageUri.isNullOrEmpty()) {
                  AsyncImage(
                    model = plant.profileImageUri,
                    contentDescription = plant.name,
                    contentScale = androidx.compose.ui.layout.ContentScale.Crop,
                    modifier = Modifier
                      .size(36.dp)
                      .clip(CircleShape)
                      .border(1.dp, PolishPrimary, CircleShape)
                  )
                  Spacer(modifier = Modifier.width(8.dp))
                } else {
                  Icon(
                    imageVector = getPlantVectorIcon(plant.emoji),
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.size(24.dp)
                  )
                  Spacer(modifier = Modifier.width(8.dp))
                }
                Column {
                  Text(
                    text = plant.name,
                    fontSize = 18.sp,
                    fontWeight = FontWeight.Bold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                  )
                  Text(
                    text = getLocalizedSpeciesName(plant.type).ifBlank { stringResource(id = R.string.plant_no_type) },
                    fontSize = 11.sp,
                    color = SoftGray,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                  )
                }
              }
            },
            navigationIcon = {
              IconButton(onClick = onDismiss, modifier = Modifier.testTag("close_detail_button")) {
                Icon(
                  imageVector = Icons.Default.ArrowBack,
                  contentDescription = stringResource(id = R.string.btn_close_details)
                )
              }
            },
            actions = {
              IconButton(
                onClick = { showEditPlantDialog = true },
                modifier = Modifier.testTag("edit_plant_button")
              ) {
                Icon(
                  imageVector = Icons.Default.Edit,
                  contentDescription = stringResource(id = R.string.edit_plant_title),
                  tint = PolishPrimary
                )
              }
              IconButton(
                onClick = { onDeletePlant(plant) },
                modifier = Modifier.testTag("delete_plant_button")
              ) {
                Icon(
                  imageVector = Icons.Default.Delete,
                  contentDescription = stringResource(id = R.string.accessibility_delete_plant),
                  tint = MaterialTheme.colorScheme.error
                )
              }
            },
            colors = TopAppBarDefaults.topAppBarColors(
              containerColor = MaterialTheme.colorScheme.surface
            )
          )
        }
      ) { paddingValues ->
        Column(
          modifier = Modifier
            .fillMaxSize()
            .padding(paddingValues)
        ) {
          // Tab bar
          TabRow(
            selectedTabIndex = selectedTab,
            containerColor = MaterialTheme.colorScheme.surface,
            contentColor = PolishPrimary
          ) {
            Tab(
              selected = selectedTab == 0,
              onClick = { selectedTab = 0 },
              modifier = Modifier.testTag("tab_summary"),
              text = {
                Row(verticalAlignment = Alignment.CenterVertically) {
                  Icon(Icons.Default.Info, contentDescription = null, modifier = Modifier.size(16.dp))
                  Spacer(modifier = Modifier.width(6.dp))
                  Text(stringResource(id = R.string.tab_summary), fontWeight = FontWeight.Bold)
                }
              }
            )
            Tab(
              selected = selectedTab == 1,
              onClick = { selectedTab = 1 },
              modifier = Modifier.testTag("tab_chronology"),
              text = {
                Row(verticalAlignment = Alignment.CenterVertically) {
                  Icon(Icons.Default.History, contentDescription = null, modifier = Modifier.size(16.dp))
                  Spacer(modifier = Modifier.width(6.dp))
                  Text(stringResource(id = R.string.tab_chronology), fontWeight = FontWeight.Bold)
                }
              }
            )
            Tab(
              selected = selectedTab == 2,
              onClick = { selectedTab = 2 },
              modifier = Modifier.testTag("tab_photos"),
              text = {
                Row(verticalAlignment = Alignment.CenterVertically) {
                  Icon(Icons.Default.PhotoLibrary, contentDescription = null, modifier = Modifier.size(16.dp))
                  Spacer(modifier = Modifier.width(6.dp))
                  Text(stringResource(id = R.string.tab_photos), fontWeight = FontWeight.Bold)
                }
              }
            )
          }

          // Content area per tab
          Box(
            modifier = Modifier
              .fillMaxWidth()
              .weight(1f)
          ) {
            when (selectedTab) {
              0 -> {
                PlantSummaryTabContent(
                  plant = plant,
                  viewModel = viewModel,
                  plantLogs = filteredLogs,
                  onChangeProfilePhoto = { showChangeProfilePhotoDialog = true },
                  onEditPlant = { showEditPlantDialog = true },
                  onQuickLogForTask = { taskType ->
                    viewModel.addWorkLog(
                      plantId = plant.id,
                      plantName = plant.name,
                      taskType = taskType,
                      notes = context.getString(R.string.quick_log_from_detail_sheet),
                      rating = 5
                    )
                    Toast.makeText(
                      context,
                      context.getString(R.string.toast_quick_action_success, taskType, plant.name),
                      Toast.LENGTH_SHORT
                    ).show()
                  }
                )
              }
              1 -> {
                PlantChronologyTabContent(
                  logs = filteredLogs,
                  photos = plantPhotos,
                  onAddLog = { showAddLogDialog = true },
                  onEditLog = { editingLog = it },
                  onDeleteLog = { logToDelete = it },
                  onEditPhoto = { editingPhoto = it },
                  onDeletePhoto = { photoToDelete = it }
                )
              }
              2 -> {
                PlantPhotosTabContent(
                  photos = plantPhotos,
                  onAddPhoto = { showAddPhotoDialog = true },
                  onSetAsProfile = { photo ->
                    viewModel.updatePlantProfilePhoto(plant.id, photo.imageUri)
                    Toast.makeText(
                      context,
                      context.getString(R.string.toast_profile_photo_updated),
                      Toast.LENGTH_SHORT
                    ).show()
                  },
                  onEditPhoto = { editingPhoto = it },
                  onDeletePhoto = { photoToDelete = it }
                )
              }
            }
          }
        }
      }
    }
  }
}

  // Supporting Edit / Action Dialogs
  if (showEditPlantDialog) {
    EditPlantDialog(
      plant = plant,
      onDismiss = { showEditPlantDialog = false },
      onConfirm = { updated ->
        viewModel.updatePlant(updated)
        Toast.makeText(context, context.getString(R.string.toast_plant_updated), Toast.LENGTH_SHORT).show()
        showEditPlantDialog = false
      }
    )
  }

  if (showChangeProfilePhotoDialog) {
    ChangeProfilePhotoDialog(
      plant = plant,
      evolutionPhotos = plantPhotos,
      onDismiss = { showChangeProfilePhotoDialog = false },
      onSelectUri = { newUri ->
        viewModel.updatePlantProfilePhoto(plant.id, newUri)
        Toast.makeText(context, context.getString(R.string.toast_profile_photo_updated), Toast.LENGTH_SHORT).show()
        showChangeProfilePhotoDialog = false
      }
    )
  }

  if (editingLog != null) {
    EditWorkLogDialog(
      log = editingLog!!,
      onDismiss = { editingLog = null },
      onConfirm = { updatedLog ->
        viewModel.updateWorkLog(updatedLog)
        Toast.makeText(context, context.getString(R.string.toast_log_updated), Toast.LENGTH_SHORT).show()
        editingLog = null
      }
    )
  }

  if (editingPhoto != null) {
    EditPhotoDialog(
      photo = editingPhoto!!,
      onDismiss = { editingPhoto = null },
      onConfirm = { updatedPhoto ->
        viewModel.updatePlantPhoto(updatedPhoto)
        Toast.makeText(context, context.getString(R.string.toast_photo_updated), Toast.LENGTH_SHORT).show()
        editingPhoto = null
      }
    )
  }

  if (showAddPhotoDialog) {
    AddPhotoDialog(
      onDismiss = { showAddPhotoDialog = false },
      onConfirm = { imageUri, notes, date ->
        viewModel.addPlantPhoto(plant.id, imageUri, notes, date)
        Toast.makeText(context, context.getString(R.string.toast_photo_added), Toast.LENGTH_SHORT).show()
        showAddPhotoDialog = false
      }
    )
  }

  if (showAddLogDialog) {
    AddLogDialog(
      plants = listOf(plant),
      preselectedPlant = plant,
      onDismiss = { showAddLogDialog = false },
      onConfirm = { selectedPlants, task, notes, rating, workDate ->
        selectedPlants.forEach { p ->
          viewModel.addWorkLog(p.id, p.name, task, notes, rating, workDate)
        }
        Toast.makeText(context, context.getString(R.string.toast_log_added, plant.name), Toast.LENGTH_SHORT).show()
        showAddLogDialog = false
      }
    )
  }

  if (logToDelete != null) {
    val log = logToDelete!!
    AlertDialog(
      onDismissRequest = { logToDelete = null },
      icon = {
        Icon(
          imageVector = Icons.Default.Warning,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.error
        )
      },
      title = { Text(stringResource(id = R.string.dialog_delete_log_title)) },
      text = { Text(stringResource(id = R.string.dialog_delete_log_message, log.plantName)) },
      confirmButton = {
        Button(
          onClick = {
            viewModel.deleteWorkLog(log.id)
            logToDelete = null
          },
          colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
        ) {
          Text(stringResource(id = R.string.btn_delete))
        }
      },
      dismissButton = {
        TextButton(onClick = { logToDelete = null }) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (photoToDelete != null) {
    val photo = photoToDelete!!
    AlertDialog(
      onDismissRequest = { photoToDelete = null },
      icon = {
        Icon(
          imageVector = Icons.Default.Warning,
          contentDescription = null,
          tint = MaterialTheme.colorScheme.error
        )
      },
      title = { Text(stringResource(id = R.string.dialog_delete_photo_title)) },
      text = { Text(stringResource(id = R.string.dialog_delete_photo_message)) },
      confirmButton = {
        Button(
          onClick = {
            viewModel.deletePlantPhoto(photo.id)
            Toast.makeText(context, context.getString(R.string.toast_photo_deleted), Toast.LENGTH_SHORT).show()
            photoToDelete = null
          },
          colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
        ) {
          Text(stringResource(id = R.string.btn_delete))
        }
      },
      dismissButton = {
        TextButton(onClick = { photoToDelete = null }) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }
}

@Composable
fun PlantSummaryTabContent(
  plant: Plant,
  viewModel: PlantViewModel,
  plantLogs: List<PlantWorkLog>,
  onChangeProfilePhoto: () -> Unit,
  onEditPlant: () -> Unit,
  onQuickLogForTask: (String) -> Unit
) {
  val scrollState = rememberScrollState()
  val context = LocalContext.current

  val currentMonthIndex = remember { Calendar.getInstance().get(Calendar.MONTH) }
  val currentMonthName = remember {
    SimpleDateFormat("MMMM", Locale.getDefault()).format(Date()).replaceFirstChar { it.uppercase() }
  }
  val matchedSpecies = remember(plant.type) {
    BonsaiSpeciesRegistry.speciesList.find {
      it.commonName.equals(plant.type, ignoreCase = true) ||
      it.scientificName.equals(plant.type, ignoreCase = true)
    }
  }

  Column(
    modifier = Modifier
      .fillMaxSize()
      .verticalScroll(scrollState)
      .padding(16.dp),
    verticalArrangement = Arrangement.spacedBy(16.dp)
  ) {
    // Hero Card
    Card(
      modifier = Modifier.fillMaxWidth(),
      shape = RoundedCornerShape(24.dp),
      colors = CardDefaults.cardColors(
        containerColor = MaterialTheme.colorScheme.surfaceVariant
      ),
      elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
      border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.3f))
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(20.dp),
        horizontalAlignment = Alignment.CenterHorizontally
      ) {
        Box(contentAlignment = Alignment.BottomEnd) {
          if (!plant.profileImageUri.isNullOrEmpty()) {
            AsyncImage(
              model = plant.profileImageUri,
              contentDescription = plant.name,
              contentScale = androidx.compose.ui.layout.ContentScale.Crop,
              modifier = Modifier
                .size(110.dp)
                .clip(CircleShape)
                .border(3.dp, PolishPrimary, CircleShape)
            )
          } else {
            Box(
              modifier = Modifier
                .size(110.dp)
                .clip(CircleShape)
                .background(MaterialTheme.colorScheme.primaryContainer)
                .border(3.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.5f), CircleShape),
              contentAlignment = Alignment.Center
            ) {
              Icon(
                imageVector = getPlantVectorIcon(plant.emoji),
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onPrimaryContainer,
                modifier = Modifier.size(56.dp)
              )
            }
          }

          IconButton(
            onClick = onChangeProfilePhoto,
            modifier = Modifier
              .size(36.dp)
              .background(PolishPrimary, CircleShape)
              .border(2.dp, Color.White, CircleShape)
              .testTag("change_profile_photo_button")
          ) {
            Icon(
              imageVector = Icons.Default.CameraAlt,
              contentDescription = stringResource(id = R.string.change_profile_photo),
              tint = Color.White,
              modifier = Modifier.size(18.dp)
            )
          }
        }

        Spacer(modifier = Modifier.height(12.dp))

        Text(
          text = plant.name,
          fontSize = 22.sp,
          fontWeight = FontWeight.Bold,
          color = MaterialTheme.colorScheme.onSurface,
          textAlign = TextAlign.Center
        )

        Text(
          text = getLocalizedSpeciesName(plant.type).ifBlank { stringResource(id = R.string.plant_no_type) },
          fontSize = 14.sp,
          color = SoftGray,
          textAlign = TextAlign.Center
        )

        if (matchedSpecies != null) {
          Text(
            text = matchedSpecies.scientificName,
            fontSize = 12.sp,
            fontStyle = androidx.compose.ui.text.font.FontStyle.Italic,
            color = SoftGray.copy(alpha = 0.8f),
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(top = 2.dp)
          )
        }

        Spacer(modifier = Modifier.height(12.dp))
        HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.15f))
        Spacer(modifier = Modifier.height(12.dp))

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.SpaceEvenly
        ) {
          Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Row(verticalAlignment = Alignment.CenterVertically) {
              Icon(Icons.Default.CalendarToday, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(14.dp))
              Spacer(modifier = Modifier.width(4.dp))
              Text(
                text = stringResource(id = R.string.plant_acquired_date_label),
                fontSize = 11.sp,
                color = SoftGray,
                fontWeight = FontWeight.SemiBold
              )
            }
            val acquiredDateStr = remember(plant.acquiredDate) {
              SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(plant.acquiredDate))
            }
            Text(
              text = acquiredDateStr,
              fontSize = 13.sp,
              fontWeight = FontWeight.Bold,
              color = MaterialTheme.colorScheme.onSurface
            )
          }

          Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Row(verticalAlignment = Alignment.CenterVertically) {
              Icon(Icons.Default.Place, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(14.dp))
              Spacer(modifier = Modifier.width(4.dp))
              Text(
                text = stringResource(id = R.string.plant_location_label),
                fontSize = 11.sp,
                color = SoftGray,
                fontWeight = FontWeight.SemiBold
              )
            }
            Text(
              text = plant.location.ifBlank { stringResource(id = R.string.plant_no_location) },
              fontSize = 13.sp,
              fontWeight = FontWeight.Bold,
              color = MaterialTheme.colorScheme.onSurface
            )
          }
        }

        if (plant.notes.isNotEmpty()) {
          Spacer(modifier = Modifier.height(12.dp))
          Text(
            text = plant.notes,
            fontSize = 13.sp,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.85f),
            modifier = Modifier
              .fillMaxWidth()
              .clip(RoundedCornerShape(12.dp))
              .background(MaterialTheme.colorScheme.surface.copy(alpha = 0.6f))
              .padding(12.dp)
          )
        }
      }
    }

    Card(
      modifier = Modifier.fillMaxWidth(),
      shape = RoundedCornerShape(24.dp),
      colors = CardDefaults.cardColors(
        containerColor = MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.12f)
      ),
      elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
      border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.15f))
    ) {
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
      ) {
        Row(
          modifier = Modifier.fillMaxWidth(),
          verticalAlignment = Alignment.CenterVertically
        ) {
          Icon(
            imageVector = Icons.Default.DateRange,
            contentDescription = null,
            tint = PolishPrimary,
            modifier = Modifier.size(24.dp)
          )
          Spacer(modifier = Modifier.width(8.dp))
          Text(
            text = stringResource(id = R.string.recommended_tasks_title, currentMonthName),
            fontSize = 16.sp,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface
          )
        }

        if (matchedSpecies != null) {
          Text(
            text = stringResource(id = R.string.recommended_tasks_desc, stringResource(id = matchedSpecies.nameRes), matchedSpecies.scientificName),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.Medium
          )

          Spacer(modifier = Modifier.height(2.dp))

          // List key tasks
          val tasksToRecommend = listOf(
            WorkTaskType.WATERING,
            WorkTaskType.FERTILIZING,
            WorkTaskType.PRUNING,
            WorkTaskType.PINCHING,
            WorkTaskType.WIRING,
            WorkTaskType.DEFOLIATION,
            WorkTaskType.REPOTTING,
            WorkTaskType.SPRAYING
          )

          tasksToRecommend.chunked(2).forEach { rowTasks ->
            Row(
              modifier = Modifier.fillMaxWidth(),
              horizontalArrangement = Arrangement.spacedBy(16.dp)
            ) {
              rowTasks.forEach { task ->
                val isRecommended = matchedSpecies.recommendedMonths[task.key]?.contains(currentMonthIndex) == true
                Row(
                  modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(12.dp))
                    .background(
                      if (isRecommended) MaterialTheme.colorScheme.primary.copy(alpha = 0.08f)
                      else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.4f)
                    )
                    .border(
                      width = 1.dp,
                      color = if (isRecommended) MaterialTheme.colorScheme.primary.copy(alpha = 0.15f)
                      else Color.Transparent,
                      shape = RoundedCornerShape(12.dp)
                    )
                    .padding(8.dp),
                  verticalAlignment = Alignment.CenterVertically
                ) {
                  Text(
                    text = if (isRecommended) "✅" else "❌",
                    fontSize = 14.sp
                  )
                  Spacer(modifier = Modifier.width(6.dp))
                  Column {
                    Text(
                      text = task.getDisplayName(),
                      fontSize = 13.sp,
                      fontWeight = FontWeight.SemiBold,
                      color = if (isRecommended) MaterialTheme.colorScheme.onSurface
                      else SoftGray
                    )
                  }
                }
              }
              // If single item in row, add spacer placeholder
              if (rowTasks.size < 2) {
                Spacer(modifier = Modifier.weight(1f))
              }
            }
          }
        } else {
          // No species matched
          Text(
            text = stringResource(id = R.string.recommended_tasks_fallback, currentMonthName),
            fontSize = 13.sp,
            color = SoftGray,
            modifier = Modifier.padding(bottom = 4.dp)
          )
        }
      }
    }

    Text(
      text = stringResource(id = R.string.last_work_by_type).uppercase(Locale.getDefault()),
      fontSize = 11.sp,
      fontWeight = FontWeight.Bold,
      color = SoftGray,
      letterSpacing = 1.sp,
      modifier = Modifier.padding(horizontal = 4.dp)
    )

    val taskCategories = WorkTaskType.entries

    taskCategories.forEach { taskEnum ->
      val categoryColor = taskEnum.color
      val latestLog = remember(plantLogs, taskEnum) {
        plantLogs.filter { WorkTaskType.fromString(it.taskType) == taskEnum }.maxByOrNull { it.workDate }
      }

      Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.2f))
      ) {
        Row(
          modifier = Modifier
            .fillMaxWidth()
            .padding(12.dp),
          verticalAlignment = Alignment.CenterVertically
        ) {
          Box(
            modifier = Modifier
              .size(40.dp)
              .clip(RoundedCornerShape(10.dp))
              .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.15f)),
            contentAlignment = Alignment.Center
          ) {
            Icon(
              imageVector = taskEnum.icon,
              contentDescription = null,
              tint = MaterialTheme.colorScheme.primary,
              modifier = Modifier.size(22.dp)
            )
          }

          Spacer(modifier = Modifier.width(12.dp))

          Column(modifier = Modifier.weight(1f)) {
            Text(
              text = taskEnum.getDisplayName(),
              fontSize = 14.sp,
              fontWeight = FontWeight.Bold,
              color = MaterialTheme.colorScheme.onSurface
            )

            if (latestLog != null) {
              val formattedDate = remember(latestLog.workDate) {
                SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(latestLog.workDate))
              }
              Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                  text = formattedDate,
                  fontSize = 12.sp,
                  fontWeight = FontWeight.SemiBold,
                  color = categoryColor
                )
                Spacer(modifier = Modifier.width(8.dp))
                Row {
                  repeat(5) { index ->
                    Icon(
                      imageVector = if (index < latestLog.rating) Icons.Filled.Star else Icons.Outlined.Star,
                      contentDescription = null,
                      tint = if (index < latestLog.rating) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.2f),
                      modifier = Modifier.size(10.dp)
                    )
                  }
                }
              }
              if (latestLog.notes.isNotEmpty()) {
                Text(
                  text = latestLog.notes,
                  fontSize = 11.sp,
                  color = SoftGray,
                  maxLines = 1,
                  overflow = TextOverflow.Ellipsis
                )
              }
            } else {
              Text(
                text = stringResource(id = R.string.no_work_recorded),
                fontSize = 12.sp,
                color = SoftGray
              )
            }
          }

          IconButton(
            onClick = { onQuickLogForTask(taskEnum.getDisplayNameWithEmoji(context)) },
            modifier = Modifier
              .size(32.dp)
              .background(categoryColor.copy(alpha = 0.15f), CircleShape)
          ) {
            Icon(
              imageVector = Icons.Default.Add,
              contentDescription = null,
              tint = categoryColor,
              modifier = Modifier.size(18.dp)
            )
          }
        }
      }
    }
  }
}

sealed interface ChronologyItem {
  val date: Long
  val id: String
}

data class LogChronologyItem(val log: PlantWorkLog) : ChronologyItem {
  override val date: Long get() = log.workDate
  override val id: String get() = "log_${log.id}"
}

data class PhotoChronologyItem(val photo: PlantPhoto) : ChronologyItem {
  override val date: Long get() = photo.addedDate
  override val id: String get() = "photo_${photo.id}"
}

@Composable
fun PlantChronologyTabContent(
  logs: List<PlantWorkLog>,
  photos: List<PlantPhoto>,
  onAddLog: () -> Unit,
  onEditLog: (PlantWorkLog) -> Unit,
  onDeleteLog: (PlantWorkLog) -> Unit,
  onEditPhoto: (PlantPhoto) -> Unit,
  onDeletePhoto: (PlantPhoto) -> Unit
) {
  val chronologyItems = remember(logs, photos) {
    val items = mutableListOf<ChronologyItem>()
    logs.forEach { items.add(LogChronologyItem(it)) }
    photos.forEach { items.add(PhotoChronologyItem(it)) }
    items.sortedByDescending { it.date }
  }

  Column(
    modifier = Modifier
      .fillMaxSize()
      .padding(16.dp)
  ) {
    Row(
      modifier = Modifier.fillMaxWidth(),
      horizontalArrangement = Arrangement.SpaceBetween,
      verticalAlignment = Alignment.CenterVertically
    ) {
      Text(
        text = stringResource(id = R.string.title_work_history).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp
      )

      Button(
        onClick = onAddLog,
        shape = RoundedCornerShape(12.dp),
        colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)
      ) {
        Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(14.dp))
        Spacer(modifier = Modifier.width(4.dp))
        Text(stringResource(id = R.string.btn_register_work), fontSize = 11.sp)
      }
    }

    Spacer(modifier = Modifier.height(10.dp))

    if (chronologyItems.isEmpty()) {
      Box(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f),
        contentAlignment = Alignment.Center
      ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
          Icon(
            imageVector = Icons.Default.History,
            contentDescription = null,
            tint = SoftGray.copy(alpha = 0.4f),
            modifier = Modifier.size(48.dp)
          )
          Spacer(modifier = Modifier.height(8.dp))
          Text(
            text = stringResource(id = R.string.empty_history_desc),
            fontSize = 13.sp,
            color = SoftGray,
            textAlign = TextAlign.Center
          )
        }
      }
    } else {
      LazyColumn(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f),
        verticalArrangement = Arrangement.spacedBy(12.dp),
        contentPadding = PaddingValues(vertical = 4.dp)
      ) {
        items(chronologyItems, key = { it.id }) { item ->
          when (item) {
            is LogChronologyItem -> {
              WorkLogCard(
                log = item.log,
                onDelete = { onDeleteLog(item.log) },
                onEdit = { onEditLog(item.log) }
              )
            }
            is PhotoChronologyItem -> {
              ChronologyPhotoCard(
                photo = item.photo,
                onDelete = { onDeletePhoto(item.photo) },
                onEdit = { onEditPhoto(item.photo) }
              )
            }
          }
        }
      }
    }
  }
}

@Composable
fun ChronologyPhotoCard(
  photo: PlantPhoto,
  onDelete: () -> Unit,
  onEdit: () -> Unit
) {
  val context = LocalContext.current
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.4f),
        shape = RoundedCornerShape(24.dp)
      )
      .testTag("photo_card_${photo.id}"),
    shape = RoundedCornerShape(24.dp),
    colors = CardDefaults.cardColors(
      containerColor = MaterialTheme.colorScheme.surfaceVariant
    ),
    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
  ) {
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .padding(16.dp),
      verticalAlignment = Alignment.Top
    ) {
      // Thumbnail badge
      Box(
        modifier = Modifier
          .size(44.dp)
          .clip(RoundedCornerShape(12.dp))
          .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.15f)),
        contentAlignment = Alignment.Center
      ) {
        AsyncImage(
          model = photo.imageUri,
          contentDescription = null,
          modifier = Modifier.fillMaxSize(),
          contentScale = androidx.compose.ui.layout.ContentScale.Crop
        )
      }

      Spacer(modifier = Modifier.width(12.dp))

      Column(
        modifier = Modifier.weight(1f)
      ) {
        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.SpaceBetween,
          verticalAlignment = Alignment.CenterVertically
        ) {
          Text(
            text = stringResource(id = R.string.title_bonsai_photos),
            fontSize = 15.sp,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface
          )
          
          val formattedDate = remember(photo.addedDate, context) {
            val now = Calendar.getInstance()
            val logCal = Calendar.getInstance().apply { timeInMillis = photo.addedDate }
            val isToday = now.get(Calendar.YEAR) == logCal.get(Calendar.YEAR) &&
                now.get(Calendar.DAY_OF_YEAR) == logCal.get(Calendar.DAY_OF_YEAR)
            val isYesterday = now.get(Calendar.YEAR) == logCal.get(Calendar.YEAR) &&
                now.get(Calendar.DAY_OF_YEAR) - logCal.get(Calendar.DAY_OF_YEAR) == 1

            if (isToday) context.getString(R.string.date_today)
            else if (isYesterday) context.getString(R.string.date_yesterday)
            else SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(photo.addedDate))
          }

          // Custom Pill shape for the date
          Box(
            modifier = Modifier
              .clip(RoundedCornerShape(100.dp))
              .background(MaterialTheme.colorScheme.primaryContainer)
              .padding(horizontal = 8.dp, vertical = 3.dp)
          ) {
            Text(
              text = formattedDate,
              fontSize = 10.sp,
              fontWeight = FontWeight.Bold,
              color = MaterialTheme.colorScheme.onPrimaryContainer
            )
          }
        }

        Spacer(modifier = Modifier.height(6.dp))

        // Large preview image inside the card
        Box(
          modifier = Modifier
            .fillMaxWidth()
            .height(120.dp)
            .clip(RoundedCornerShape(12.dp))
        ) {
          AsyncImage(
            model = photo.imageUri,
            contentDescription = stringResource(id = R.string.accessibility_bonsai_photo),
            contentScale = androidx.compose.ui.layout.ContentScale.Crop,
            modifier = Modifier.fillMaxSize()
          )
        }

        if (photo.notes.isNotEmpty()) {
          Spacer(modifier = Modifier.height(8.dp))
          Text(
            text = photo.notes,
            fontSize = 13.sp,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.8f)
          )
        }
      }

      Spacer(modifier = Modifier.width(4.dp))

      Row {
        IconButton(
          onClick = onEdit,
          modifier = Modifier.size(32.dp)
        ) {
          Icon(
            imageVector = Icons.Default.Edit,
            contentDescription = stringResource(id = R.string.btn_edit),
            tint = PolishPrimary,
            modifier = Modifier.size(18.dp)
          )
        }

        IconButton(
          onClick = onDelete,
          modifier = Modifier.size(32.dp)
        ) {
          Icon(
            imageVector = Icons.Default.Delete,
            contentDescription = stringResource(id = R.string.accessibility_delete_photo),
            tint = MaterialTheme.colorScheme.error.copy(alpha = 0.7f),
            modifier = Modifier.size(18.dp)
          )
        }
      }
    }
  }
}

@Composable
fun PlantPhotosTabContent(
  photos: List<PlantPhoto>,
  onAddPhoto: () -> Unit,
  onSetAsProfile: (PlantPhoto) -> Unit,
  onEditPhoto: (PlantPhoto) -> Unit,
  onDeletePhoto: (PlantPhoto) -> Unit
) {
  Column(
    modifier = Modifier
      .fillMaxSize()
      .padding(16.dp)
  ) {
    Row(
      modifier = Modifier.fillMaxWidth(),
      horizontalArrangement = Arrangement.SpaceBetween,
      verticalAlignment = Alignment.CenterVertically
    ) {
      Text(
        text = stringResource(id = R.string.title_bonsai_photos).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp
      )

      Button(
        onClick = onAddPhoto,
        shape = RoundedCornerShape(12.dp),
        colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)
      ) {
        Icon(Icons.Default.CameraAlt, contentDescription = null, modifier = Modifier.size(14.dp))
        Spacer(modifier = Modifier.width(4.dp))
        Text(stringResource(id = R.string.btn_add_photo), fontSize = 11.sp)
      }
    }

    Spacer(modifier = Modifier.height(10.dp))

    if (photos.isEmpty()) {
      Box(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f),
        contentAlignment = Alignment.Center
      ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
          Icon(
            imageVector = Icons.Default.PhotoLibrary,
            contentDescription = null,
            tint = SoftGray.copy(alpha = 0.4f),
            modifier = Modifier.size(48.dp)
          )
          Spacer(modifier = Modifier.height(8.dp))
          Text(
            text = stringResource(id = R.string.empty_photos_desc),
            fontSize = 13.sp,
            color = SoftGray,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 16.dp)
          )
        }
      }
    } else {
      LazyColumn(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f),
        verticalArrangement = Arrangement.spacedBy(12.dp),
        contentPadding = PaddingValues(vertical = 4.dp)
      ) {
        items(photos, key = { it.id }) { photo ->
          val formattedDate = remember(photo.addedDate) {
            SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(photo.addedDate))
          }
          Card(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(16.dp),
            colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f)),
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.2f))
          ) {
            Column(modifier = Modifier.fillMaxWidth()) {
              Box(
                modifier = Modifier
                  .fillMaxWidth()
                  .height(180.dp)
              ) {
                AsyncImage(
                  model = photo.imageUri,
                  contentDescription = stringResource(id = R.string.accessibility_bonsai_photo),
                  modifier = Modifier.fillMaxSize(),
                  contentScale = androidx.compose.ui.layout.ContentScale.Crop
                )

                Box(
                  modifier = Modifier
                    .align(Alignment.BottomStart)
                    .padding(8.dp)
                    .clip(RoundedCornerShape(8.dp))
                    .background(Color.Black.copy(alpha = 0.65f))
                    .padding(horizontal = 8.dp, vertical = 3.dp)
                ) {
                  Text(
                    text = formattedDate,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    color = Color.White
                  )
                }

                Row(
                  modifier = Modifier
                    .align(Alignment.TopEnd)
                    .padding(6.dp),
                  horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                  IconButton(
                    onClick = { onEditPhoto(photo) },
                    modifier = Modifier
                      .background(Color.Black.copy(alpha = 0.65f), CircleShape)
                      .size(32.dp)
                  ) {
                    Icon(
                      imageVector = Icons.Default.Edit,
                      contentDescription = stringResource(id = R.string.edit_photo_title),
                      tint = Color.White,
                      modifier = Modifier.size(16.dp)
                    )
                  }

                  IconButton(
                    onClick = { onDeletePhoto(photo) },
                    modifier = Modifier
                      .background(Color.Black.copy(alpha = 0.65f), CircleShape)
                      .size(32.dp)
                  ) {
                    Icon(
                      imageVector = Icons.Default.Delete,
                      contentDescription = stringResource(id = R.string.accessibility_delete_photo),
                      tint = MaterialTheme.colorScheme.error,
                      modifier = Modifier.size(16.dp)
                    )
                  }
                }
              }

              if (photo.notes.isNotEmpty()) {
                Text(
                  text = photo.notes,
                  fontSize = 13.sp,
                  color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.85f),
                  modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp)
                )
              }

              TextButton(
                onClick = { onSetAsProfile(photo) },
                modifier = Modifier
                  .align(Alignment.End)
                  .padding(end = 8.dp, bottom = 4.dp),
                colors = ButtonDefaults.textButtonColors(contentColor = PolishPrimary)
              ) {
                Icon(Icons.Default.Star, contentDescription = null, modifier = Modifier.size(14.dp))
                Spacer(modifier = Modifier.width(4.dp))
                Text(stringResource(id = R.string.set_as_profile_photo), fontSize = 12.sp, fontWeight = FontWeight.Bold)
              }
            }
          }
        }
      }
    }
  }
}

@Composable
fun EditPlantDialog(
  plant: Plant,
  onDismiss: () -> Unit,
  onConfirm: (Plant) -> Unit
) {
  var name by remember { mutableStateOf(plant.name) }
  var type by remember { mutableStateOf(plant.type) }
  var location by remember { mutableStateOf(plant.location) }
  var notes by remember { mutableStateOf(plant.notes) }
  var acquiredDate by remember { mutableLongStateOf(plant.acquiredDate) }
  var showSpeciesPicker by remember { mutableStateOf(false) }
  var showDatePicker by remember { mutableStateOf(false) }

  AlertDialog(
    onDismissRequest = onDismiss,
    title = { Text(stringResource(id = R.string.edit_plant_title)) },
    text = {
      Column(
        verticalArrangement = Arrangement.spacedBy(10.dp),
        modifier = Modifier
          .fillMaxWidth()
          .verticalScroll(rememberScrollState())
      ) {
        OutlinedTextField(
          value = name,
          onValueChange = { name = it },
          label = { Text(stringResource(id = R.string.plant_name_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth()
        )

        OutlinedTextField(
          value = type,
          onValueChange = { type = it },
          label = { Text(stringResource(id = R.string.plant_species_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          trailingIcon = {
            IconButton(onClick = { showSpeciesPicker = true }) {
              Icon(
                imageVector = Icons.Default.List,
                contentDescription = stringResource(id = R.string.accessibility_select_species),
                tint = PolishPrimary
              )
            }
          }
        )

        if (showSpeciesPicker) {
          SpeciesPickerDialog(
            onDismiss = { showSpeciesPicker = false },
            onSelect = { selected ->
              type = selected.commonName
            }
          )
        }

        OutlinedTextField(
          value = location,
          onValueChange = { location = it },
          label = { Text(stringResource(id = R.string.plant_location_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth()
        )

        OutlinedButton(
          onClick = { showDatePicker = true },
          modifier = Modifier.fillMaxWidth()
        ) {
          val dateStr = SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(acquiredDate))
          Icon(Icons.Default.CalendarToday, contentDescription = null, modifier = Modifier.size(16.dp))
          Spacer(modifier = Modifier.width(8.dp))
          Text(stringResource(id = R.string.plant_acquired_date_format, dateStr))
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = acquiredDate,
            onDateSelected = { acquiredDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.plant_notes_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          minLines = 2
        )
      }
    },
    confirmButton = {
      Button(
        onClick = {
          if (name.isNotBlank()) {
            onConfirm(
              plant.copy(
                name = name.trim(),
                type = type.trim(),
                location = location.trim(),
                emoji = plant.emoji.ifBlank { "🪴" },
                acquiredDate = acquiredDate,
                notes = notes.trim()
              )
            )
          }
        },
        enabled = name.isNotBlank()
      ) {
        Text(stringResource(id = R.string.btn_save))
      }
    },
    dismissButton = {
      TextButton(onClick = onDismiss) {
        Text(stringResource(id = R.string.btn_cancel))
      }
    },
    shape = RoundedCornerShape(24.dp)
  )
}

@Composable
fun EditWorkLogDialog(
  log: PlantWorkLog,
  onDismiss: () -> Unit,
  onConfirm: (PlantWorkLog) -> Unit
) {
  var selectedTaskEnum by remember(log.taskType) { mutableStateOf(WorkTaskType.fromString(log.taskType)) }
  var rating by remember { mutableIntStateOf(log.rating) }
  var notes by remember { mutableStateOf(log.notes) }
  var workDate by remember { mutableLongStateOf(log.workDate) }
  var showDatePicker by remember { mutableStateOf(false) }
  val context = LocalContext.current

  AlertDialog(
    onDismissRequest = onDismiss,
    title = { Text(stringResource(id = R.string.edit_log_title)) },
    text = {
      Column(
        verticalArrangement = Arrangement.spacedBy(10.dp),
        modifier = Modifier
          .fillMaxWidth()
          .verticalScroll(rememberScrollState())
      ) {
        Text(
          text = stringResource(id = R.string.dialog_add_log_type_label),
          fontSize = 12.sp,
          fontWeight = FontWeight.Bold,
          color = SoftGray
        )

        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
          WorkTaskType.entries.chunked(2).forEach { rowTasks ->
            Row(
              modifier = Modifier.fillMaxWidth(),
              horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
              rowTasks.forEach { taskEnum ->
                val isSelected = selectedTaskEnum == taskEnum
                FilterChip(
                  selected = isSelected,
                  onClick = { selectedTaskEnum = taskEnum },
                  leadingIcon = {
                    Icon(
                      imageVector = taskEnum.icon,
                      contentDescription = null,
                      tint = if (isSelected) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.primary,
                      modifier = Modifier.size(16.dp)
                    )
                  },
                  label = { Text(taskEnum.getDisplayName(), fontSize = 12.sp) },
                  modifier = Modifier.weight(1f)
                )
              }
              if (rowTasks.size < 2) {
                Spacer(modifier = Modifier.weight(1f))
              }
            }
          }
        }

        OutlinedButton(
          onClick = { showDatePicker = true },
          modifier = Modifier.fillMaxWidth()
        ) {
          val dateStr = SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(workDate))
          Icon(Icons.Default.CalendarToday, contentDescription = null, modifier = Modifier.size(16.dp))
          Spacer(modifier = Modifier.width(8.dp))
          Text(dateStr)
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = workDate,
            onDateSelected = { workDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        Text(
          text = stringResource(id = R.string.dialog_add_log_health_label),
          fontSize = 12.sp,
          fontWeight = FontWeight.Bold,
          color = SoftGray
        )

        Row(
          modifier = Modifier.fillMaxWidth(),
          horizontalArrangement = Arrangement.Center
        ) {
          repeat(5) { index ->
            val starIndex = index + 1
            IconButton(onClick = { rating = starIndex }) {
              Icon(
                imageVector = if (starIndex <= rating) Icons.Filled.Star else Icons.Outlined.Star,
                contentDescription = null,
                tint = if (starIndex <= rating) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.3f),
                modifier = Modifier.size(28.dp)
              )
            }
          }
        }

        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_log_notes_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          minLines = 2
        )
      }
    },
    confirmButton = {
      Button(
        onClick = {
          onConfirm(
            log.copy(
              taskType = selectedTaskEnum.getDisplayNameWithEmoji(context),
              rating = rating,
              notes = notes.trim(),
              workDate = workDate
            )
          )
        }
      ) {
        Text(stringResource(id = R.string.btn_save))
      }
    },
    dismissButton = {
      TextButton(onClick = onDismiss) {
        Text(stringResource(id = R.string.btn_cancel))
      }
    },
    shape = RoundedCornerShape(24.dp)
  )
}

@Composable
fun EditPhotoDialog(
  photo: PlantPhoto,
  onDismiss: () -> Unit,
  onConfirm: (PlantPhoto) -> Unit
) {
  var notes by remember { mutableStateOf(photo.notes) }
  var imageUri by remember { mutableStateOf(photo.imageUri) }
  var addedDate by remember { mutableLongStateOf(photo.addedDate) }
  var showDatePicker by remember { mutableStateOf(false) }

  AlertDialog(
    onDismissRequest = onDismiss,
    title = { Text(stringResource(id = R.string.edit_photo_title)) },
    text = {
      Column(
        verticalArrangement = Arrangement.spacedBy(10.dp),
        modifier = Modifier.fillMaxWidth()
      ) {
        Box(
          modifier = Modifier
            .fillMaxWidth()
            .height(140.dp)
            .clip(RoundedCornerShape(12.dp))
        ) {
          AsyncImage(
            model = imageUri,
            contentDescription = null,
            contentScale = androidx.compose.ui.layout.ContentScale.Crop,
            modifier = Modifier.fillMaxSize()
          )
        }

        OutlinedButton(
          onClick = { showDatePicker = true },
          modifier = Modifier.fillMaxWidth(),
          shape = RoundedCornerShape(12.dp),
          colors = ButtonDefaults.outlinedButtonColors(contentColor = PolishPrimary)
        ) {
          val dateStr = SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(addedDate))
          Icon(Icons.Default.CalendarToday, contentDescription = null, modifier = Modifier.size(16.dp))
          Spacer(modifier = Modifier.width(8.dp))
          Text(text = stringResource(id = R.string.dialog_add_photo_date_label, dateStr), fontSize = 13.sp)
        }

        if (showDatePicker) {
          BonsaiDatePickerDialog(
            initialDateMillis = addedDate,
            onDateSelected = { addedDate = it },
            onDismiss = { showDatePicker = false }
          )
        }

        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_photo_notes_label)) },
          keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
          modifier = Modifier.fillMaxWidth(),
          minLines = 2
        )
      }
    },
    confirmButton = {
      Button(
        onClick = {
          onConfirm(
            photo.copy(
              imageUri = imageUri,
              notes = notes.trim(),
              addedDate = addedDate
            )
          )
        }
      ) {
        Text(stringResource(id = R.string.btn_save))
      }
    },
    dismissButton = {
      TextButton(onClick = onDismiss) {
        Text(stringResource(id = R.string.btn_cancel))
      }
    },
    shape = RoundedCornerShape(24.dp)
  )
}

@Composable
fun ChangeProfilePhotoDialog(
  plant: Plant,
  evolutionPhotos: List<PlantPhoto>,
  onDismiss: () -> Unit,
  onSelectUri: (String?) -> Unit
) {
  AlertDialog(
    onDismissRequest = onDismiss,
    title = { Text(stringResource(id = R.string.change_profile_photo)) },
    text = {
      Column(
        verticalArrangement = Arrangement.spacedBy(12.dp),
        modifier = Modifier
          .fillMaxWidth()
          .verticalScroll(rememberScrollState())
      ) {
        if (evolutionPhotos.isNotEmpty()) {
          Text(
            text = stringResource(id = R.string.select_from_evolution_photos),
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            color = SoftGray
          )

          LazyRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.fillMaxWidth()
          ) {
            items(evolutionPhotos, key = { it.id }) { photo ->
              Box(
                modifier = Modifier
                  .size(70.dp)
                  .clip(RoundedCornerShape(12.dp))
                  .border(
                    width = if (plant.profileImageUri == photo.imageUri) 3.dp else 1.dp,
                    color = if (plant.profileImageUri == photo.imageUri) PolishPrimary else Color.Transparent,
                    shape = RoundedCornerShape(12.dp)
                  )
                  .clickable { onSelectUri(photo.imageUri) }
              ) {
                AsyncImage(
                  model = photo.imageUri,
                  contentDescription = null,
                  contentScale = androidx.compose.ui.layout.ContentScale.Crop,
                  modifier = Modifier.fillMaxSize()
                )
              }
            }
          }
        } else {
          Text(
            text = stringResource(id = R.string.no_evolution_photos_available),
            fontSize = 13.sp,
            color = SoftGray
          )
        }

        if (plant.profileImageUri != null) {
          HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.2f))

          OutlinedButton(
            onClick = { onSelectUri(null) },
            colors = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.error),
            modifier = Modifier.fillMaxWidth()
          ) {
            Icon(Icons.Default.Delete, contentDescription = null, modifier = Modifier.size(16.dp))
            Spacer(modifier = Modifier.width(6.dp))
            Text(stringResource(id = R.string.btn_remove_current_profile_photo))
          }
        }
      }
    },
    confirmButton = {
      TextButton(onClick = onDismiss) {
        Text(stringResource(id = R.string.btn_cancel))
      }
    },
    shape = RoundedCornerShape(24.dp)
  )
}
