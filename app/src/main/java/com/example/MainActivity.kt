package com.example

import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedVisibility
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
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalClipboardManager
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
import com.example.data.Plant
import com.example.data.PlantWorkLog
import com.example.ui.PlantViewModel
import com.example.ui.theme.MyApplicationTheme
import com.example.ui.theme.PolishAccent
import com.example.ui.theme.PolishOnAccent
import com.example.ui.theme.PolishPrimary
import com.example.ui.theme.PolishSecondary
import com.example.ui.theme.PolishTerracotta
import com.example.ui.theme.SoftGray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : ComponentActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    enableEdgeToEdge()
    setContent {
      MyApplicationTheme {
        Scaffold(
          modifier = Modifier.fillMaxSize()
        ) { innerPadding ->
          PlantAppScreen(
            modifier = Modifier
              .fillMaxSize()
              .padding(innerPadding)
          )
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
  var showClipboardImportDialog by remember { mutableStateOf(false) }
  var showClearConfirmDialog by remember { mutableStateOf(false) }
  var showConfigureGeminiDialog by remember { mutableStateOf(false) }
  var showAiAdviceDialog by remember { mutableStateOf(false) }
  var selectedPlantForAi by remember { mutableStateOf<Plant?>(null) }
  var preselectedPlantForLog by remember { mutableStateOf<Plant?>(null) }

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
          percentage = progressPercent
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

              val tasks = listOf("Riego 💧", "Abonado 🧪", "Poda ✂️", "Transplante 🪴", "Limpieza 🧼", "Otro 📝")
              items(tasks) { task ->
                CustomChip(
                  selected = filterTaskType == task,
                  onClick = { viewModel.filterTaskType.value = task },
                  label = task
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
                      Text(selectedPlant.emoji, modifier = Modifier.padding(end = 6.dp))
                      Text(
                        text = "Filtrando por: ${selectedPlant.name}",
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
                  onDelete = { viewModel.deleteWorkLog(log.id) }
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
                  onDelete = { viewModel.deletePlant(plant.id) },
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
                      notes = "Registro rápido desde la ficha de planta",
                      rating = 5
                    )
                    val formatMsg = context.getString(R.string.toast_quick_action_success, taskType, plant.name)
                    Toast.makeText(context, formatMsg, Toast.LENGTH_SHORT).show()
                  },
                  onAddCustomLog = {
                    preselectedPlantForLog = plant
                    showAddLogDialog = true
                  },
                  onAiAdvice = {
                    if (!viewModel.isGeminiEnabled() || viewModel.getGeminiApiKey().isBlank()) {
                      showConfigureGeminiDialog = true
                    } else {
                      selectedPlantForAi = plant
                      showAiAdviceDialog = true
                    }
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
            onShowClipboardImportDialog = { showClipboardImportDialog = true },
            onShowClearConfirmDialog = { showClearConfirmDialog = true },
            onCreateFileBackup = {
              val backupFilename = "trabajo_plantas_backup_${System.currentTimeMillis()}.json"
              createDocumentLauncher.launch(backupFilename)
            },
            onOpenFileBackup = {
              openDocumentLauncher.launch(arrayOf("application/json"))
            },
            onShowConfigureGeminiDialog = { showConfigureGeminiDialog = true },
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
      onConfirm = { name, type, location, emoji, notes ->
        viewModel.addPlant(name, type, location, emoji, notes)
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
      onConfirm = { selectedPlant, taskType, notes, rating ->
        viewModel.addWorkLog(
          plantId = selectedPlant.id,
          plantName = selectedPlant.name,
          taskType = taskType,
          notes = notes,
          rating = rating
        )
        showAddLogDialog = false
        val msg = context.getString(R.string.toast_log_added, selectedPlant.name)
        Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
      }
    )
  }

  if (showClipboardImportDialog) {
    ImportClipboardDialog(
      onDismiss = { showClipboardImportDialog = false },
      onConfirm = { pastedJson ->
        if (pastedJson.isBlank()) {
          Toast.makeText(context, context.getString(R.string.toast_clipboard_empty), Toast.LENGTH_SHORT).show()
        } else {
          viewModel.importBackup(
            jsonString = pastedJson,
            onSuccess = {
              showClipboardImportDialog = false
              Toast.makeText(context, context.getString(R.string.toast_import_success), Toast.LENGTH_SHORT).show()
            },
            onError = { error ->
              Toast.makeText(context, context.getString(R.string.toast_invalid_json) + ": " + error, Toast.LENGTH_LONG).show()
            }
          )
        }
      }
    )
  }

  if (showClearConfirmDialog) {
    AlertDialog(
      onDismissRequest = { showClearConfirmDialog = false },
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

  if (showConfigureGeminiDialog) {
    var apiKeyText by remember { mutableStateOf(viewModel.getGeminiApiKey()) }
    var geminiEnabledCheck by remember { mutableStateOf(viewModel.isGeminiEnabled()) }

    AlertDialog(
      onDismissRequest = { showConfigureGeminiDialog = false },
      title = {
        Row(
          verticalAlignment = Alignment.CenterVertically,
          horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
          Icon(Icons.Filled.Android, contentDescription = null, tint = PolishPrimary)
          Text(stringResource(id = R.string.dialog_gemini_title))
        }
      },
      text = {
        Column(
          modifier = Modifier.fillMaxWidth(),
          verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
          Text(
            text = stringResource(id = R.string.dialog_gemini_desc),
            style = MaterialTheme.typography.bodyMedium
          )

          OutlinedTextField(
            value = apiKeyText,
            onValueChange = { apiKeyText = it },
            label = { Text(stringResource(id = R.string.dialog_gemini_key_label)) },
            placeholder = { Text(stringResource(id = R.string.dialog_gemini_key_placeholder)) },
            modifier = Modifier.fillMaxWidth().testTag("gemini_key_input"),
            singleLine = true,
            shape = RoundedCornerShape(12.dp)
          )

          Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.fillMaxWidth().clickable { geminiEnabledCheck = !geminiEnabledCheck }
          ) {
            Checkbox(
              checked = geminiEnabledCheck,
              onCheckedChange = { geminiEnabledCheck = it },
              modifier = Modifier.testTag("gemini_enabled_checkbox")
            )
            Spacer(modifier = Modifier.width(8.dp))
            Text(stringResource(id = R.string.dialog_gemini_enable_label), style = MaterialTheme.typography.bodyLarge)
          }

          TextButton(
            onClick = {
              val intent = android.content.Intent(android.content.Intent.ACTION_VIEW, android.net.Uri.parse("https://aistudio.google.com/"))
              context.startActivity(intent)
            },
            modifier = Modifier.align(Alignment.CenterHorizontally).testTag("gemini_get_key_link")
          ) {
            Icon(Icons.Filled.OpenInNew, contentDescription = null, modifier = Modifier.size(16.dp))
            Spacer(modifier = Modifier.width(4.dp))
            Text(
              text = stringResource(id = R.string.dialog_gemini_get_key_link),
              style = MaterialTheme.typography.bodyMedium.copy(color = PolishPrimary, textDecoration = androidx.compose.ui.text.style.TextDecoration.Underline)
            )
          }
        }
      },
      confirmButton = {
        Button(
          onClick = {
            viewModel.setGeminiApiKey(apiKeyText)
            viewModel.setGeminiEnabled(geminiEnabledCheck)
            showConfigureGeminiDialog = false
            Toast.makeText(context, context.getString(R.string.toast_export_success), Toast.LENGTH_SHORT).show()
          },
          colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
          modifier = Modifier.testTag("gemini_save_button")
        ) {
          Text(stringResource(id = R.string.dialog_gemini_btn_save))
        }
      },
      dismissButton = {
        TextButton(
          onClick = { showConfigureGeminiDialog = false },
          modifier = Modifier.testTag("gemini_cancel_button")
        ) {
          Text(stringResource(id = R.string.btn_cancel))
        }
      },
      shape = RoundedCornerShape(24.dp)
    )
  }

  if (showAiAdviceDialog) {
    val plant = selectedPlantForAi
    if (plant != null) {
      val aiResult by viewModel.aiResult.collectAsStateWithLifecycle()
      val aiLoading by viewModel.aiLoading.collectAsStateWithLifecycle()
      val aiError by viewModel.aiError.collectAsStateWithLifecycle()
      val clipboardManager = LocalClipboardManager.current

      // Fetch advice if not loaded and not loading yet
      LaunchedEffect(plant.id) {
        val plantLogs = allLogsRaw.filter { it.plantId == plant.id }
        viewModel.generateCareAdvice(plant, plantLogs)
      }

      Dialog(
        onDismissRequest = {
          viewModel.clearAiState()
          showAiAdviceDialog = false
        }
      ) {
        Card(
          modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp)
            .testTag("ai_advice_dialog_card"),
          shape = RoundedCornerShape(24.dp),
          colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
          border = BorderStroke(1.dp, PolishPrimary.copy(alpha = 0.2f))
        ) {
          Column(
            modifier = Modifier
              .fillMaxWidth()
              .padding(24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
          ) {
            // Header
            Row(
              modifier = Modifier.fillMaxWidth(),
              verticalAlignment = Alignment.CenterVertically,
              horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
              Box(
                modifier = Modifier
                  .size(48.dp)
                  .background(PolishPrimary.copy(alpha = 0.1f), CircleShape),
                contentAlignment = Alignment.Center
              ) {
                Text(plant.emoji.ifBlank { "🪴" }, fontSize = 24.sp)
              }
              Column {
                Text(
                  text = stringResource(id = R.string.dialog_ai_advice_title),
                  style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold, color = PolishPrimary)
                )
                Text(
                  text = plant.name,
                  style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold)
                )
              }
            }

            HorizontalDivider(color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.1f))

            // Body
            Box(
              modifier = Modifier
                .weight(1f, fill = false)
                .fillMaxWidth(),
              contentAlignment = Alignment.Center
            ) {
              if (aiLoading) {
                Column(
                  horizontalAlignment = Alignment.CenterHorizontally,
                  verticalArrangement = Arrangement.spacedBy(12.dp),
                  modifier = Modifier.padding(16.dp)
                ) {
                  CircularProgressIndicator(color = PolishPrimary)
                  Text(
                    text = stringResource(id = R.string.ai_advice_loading),
                    style = MaterialTheme.typography.bodyMedium,
                    textAlign = TextAlign.Center,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f)
                  )
                }
              } else if (aiError != null) {
                Column(
                  horizontalAlignment = Alignment.CenterHorizontally,
                  verticalArrangement = Arrangement.spacedBy(8.dp),
                  modifier = Modifier.padding(16.dp)
                ) {
                  Icon(Icons.Filled.Warning, contentDescription = null, tint = MaterialTheme.colorScheme.error, modifier = Modifier.size(36.dp))
                  Text(
                    text = stringResource(id = R.string.ai_advice_error_prefix, aiError ?: ""),
                    style = MaterialTheme.typography.bodyMedium,
                    textAlign = TextAlign.Center,
                    color = MaterialTheme.colorScheme.error
                  )
                }
              } else if (aiResult != null) {
                LazyColumn(
                  modifier = Modifier.fillMaxWidth().heightIn(max = 300.dp),
                  verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                  item {
                    Text(
                      text = aiResult ?: "",
                      style = MaterialTheme.typography.bodyLarge,
                      lineHeight = 22.sp,
                      color = MaterialTheme.colorScheme.onSurface
                    )
                  }
                }
              }
            }

            HorizontalDivider(color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.1f))

            // Footer buttons
            Row(
              modifier = Modifier.fillMaxWidth(),
              horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.End)
            ) {
              TextButton(
                onClick = {
                  viewModel.clearAiState()
                  showAiAdviceDialog = false
                },
                modifier = Modifier.testTag("ai_advice_close_button")
              ) {
                Text(stringResource(id = R.string.btn_cancel))
              }

              if (aiResult != null && !aiLoading && aiError == null) {
                Button(
                  onClick = {
                    clipboardManager.setText(AnnotatedString(aiResult ?: ""))
                    Toast.makeText(context, context.getString(R.string.toast_ai_advice_copied), Toast.LENGTH_SHORT).show()
                  },
                  colors = ButtonDefaults.buttonColors(containerColor = PolishPrimary),
                  modifier = Modifier.testTag("ai_advice_copy_button")
                ) {
                  Icon(Icons.Filled.ContentCopy, contentDescription = null, modifier = Modifier.size(16.dp))
                  Spacer(modifier = Modifier.width(4.dp))
                  Text(stringResource(id = R.string.ai_advice_btn_copy))
                }
              }
            }
          }
        }
      }
    }
  }
}

// ---------------- SETTINGS SCREEN ----------------

@Composable
fun SettingsScreen(
  viewModel: PlantViewModel,
  onShowClipboardImportDialog: () -> Unit,
  onShowClearConfirmDialog: () -> Unit,
  onCreateFileBackup: () -> Unit,
  onOpenFileBackup: () -> Unit,
  onShowConfigureGeminiDialog: () -> Unit,
  modifier: Modifier = Modifier
) {
  val context = LocalContext.current
  val clipboardManager = LocalClipboardManager.current

  LazyColumn(
    modifier = modifier,
    contentPadding = PaddingValues(16.dp),
    verticalArrangement = Arrangement.spacedBy(16.dp)
  ) {
    // Gemini AI Assistant Settings Section
    item {
      Text(
        text = stringResource(id = R.string.settings_section_gemini).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(bottom = 8.dp)
      )
    }

    item {
      val isEnabled = viewModel.isGeminiEnabled()
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_configure_gemini),
        description = stringResource(id = R.string.settings_desc_gemini) + "\n\n" + 
          stringResource(id = if (isEnabled) R.string.settings_gemini_status_enabled else R.string.settings_gemini_status_disabled),
        icon = Icons.Default.Android,
        color = if (isEnabled) PolishPrimary else SoftGray,
        onClick = onShowConfigureGeminiDialog
      )
    }

    item {
      Spacer(modifier = Modifier.height(16.dp))
    }

    item {
      Text(
        text = stringResource(id = R.string.settings_section_data).uppercase(Locale.getDefault()),
        fontSize = 11.sp,
        fontWeight = FontWeight.Bold,
        color = SoftGray,
        letterSpacing = 1.sp,
        modifier = Modifier.padding(bottom = 8.dp)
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

    // 3. Export Clipboard
    item {
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_export_clipboard),
        description = stringResource(id = R.string.settings_desc_export_clipboard),
        icon = Icons.Default.ContentCopy,
        color = PolishSecondary,
        onClick = {
          val json = viewModel.exportBackup()
          clipboardManager.setText(AnnotatedString(json))
          Toast.makeText(context, context.getString(R.string.toast_export_clipboard_success), Toast.LENGTH_SHORT).show()
        }
      )
    }

    // 4. Import Clipboard
    item {
      SettingsItemCard(
        title = stringResource(id = R.string.settings_btn_import_clipboard),
        description = stringResource(id = R.string.settings_desc_import_clipboard),
        icon = Icons.Default.AssignmentReturned,
        color = PolishPrimary,
        onClick = onShowClipboardImportDialog
      )
    }

    // 5. Clear Database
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
  percentage: Int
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

      // Elegant Circle display of progress metric
      Box(
        modifier = Modifier
          .size(56.dp)
          .clip(CircleShape)
          .background(PolishPrimary),
        contentAlignment = Alignment.Center
      ) {
        Text(
          text = "$percentage%",
          fontSize = 14.sp,
          fontWeight = FontWeight.Bold,
          color = Color.White
        )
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
  label: String
) {
  Surface(
    shape = RoundedCornerShape(12.dp),
    color = if (selected) PolishPrimary else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f),
    border = BorderStroke(
      width = 1.dp,
      color = if (selected) PolishPrimary else MaterialTheme.colorScheme.outline.copy(alpha = 0.2f)
    ),
    modifier = Modifier
      .clickable { onClick() }
      .padding(vertical = 4.dp)
  ) {
    Text(
      text = label,
      fontSize = 12.sp,
      fontWeight = if (selected) FontWeight.Bold else FontWeight.Normal,
      color = if (selected) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
      modifier = Modifier.padding(horizontal = 14.dp, vertical = 6.dp)
    )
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
  onDelete: () -> Unit
) {
  // Refined organic category colors
  val iconInfo = remember(log.taskType) {
    when {
      log.taskType.contains("Riego") -> Pair("💧", Color(0xFF3A6931))
      log.taskType.contains("Abonado") -> Pair("🧪", Color(0xFFC85A32))
      log.taskType.contains("Poda") -> Pair("✂️", Color(0xFFD97706))
      log.taskType.contains("Transplante") -> Pair("🪴", Color(0xFF8B5A2B))
      log.taskType.contains("Limpieza") -> Pair("🧼", Color(0xFF06B6D4))
      else -> Pair("📝", Color(0xFF5E8C71))
    }
  }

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
          .background(iconInfo.second.copy(alpha = 0.15f)),
        contentAlignment = Alignment.Center
      ) {
        Text(iconInfo.first, fontSize = 22.sp)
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
          
          // Custom Pill shape for the date
          Box(
            modifier = Modifier
              .clip(RoundedCornerShape(100.dp))
              .background(PolishAccent)
              .padding(horizontal = 8.dp, vertical = 3.dp)
          ) {
            Text(
              text = "Hoy",
              fontSize = 10.sp,
              fontWeight = FontWeight.Bold,
              color = PolishPrimary
            )
          }
        }

        Spacer(modifier = Modifier.height(2.dp))

        Row(
          verticalAlignment = Alignment.CenterVertically,
          modifier = Modifier.fillMaxWidth()
        ) {
          Text(
            text = log.taskType,
            fontSize = 11.sp,
            color = iconInfo.second,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier
              .clip(RoundedCornerShape(4.dp))
              .background(iconInfo.second.copy(alpha = 0.08f))
              .padding(horizontal = 6.dp, vertical = 2.dp)
          )
          Spacer(modifier = Modifier.width(8.dp))
          
          // Small health stars rating
          Row {
            repeat(5) { index ->
              Icon(
                imageVector = if (index < log.rating) Icons.Filled.Star else Icons.Outlined.Star,
                contentDescription = null,
                tint = if (index < log.rating) PolishTerracotta else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.2f),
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

@Composable
fun PlantCard(
  plant: Plant,
  onDelete: () -> Unit,
  onFilter: () -> Unit,
  onQuickAction: (String) -> Unit,
  onAddCustomLog: () -> Unit,
  onAiAdvice: () -> Unit
) {
  Card(
    modifier = Modifier
      .fillMaxWidth()
      .border(
        width = 1.dp,
        color = MaterialTheme.colorScheme.outline.copy(alpha = 0.4f),
        shape = RoundedCornerShape(24.dp)
      )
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
        // Plant emoji circle badge
        Box(
          modifier = Modifier
            .size(54.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(PolishAccent),
          contentAlignment = Alignment.Center
        ) {
          Text(plant.emoji, fontSize = 28.sp)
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
            text = plant.type.ifBlank { stringResource(id = R.string.plant_no_type) },
            fontSize = 13.sp,
            color = SoftGray,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
          )

          Spacer(modifier = Modifier.height(4.dp))

          Row(
            verticalAlignment = Alignment.CenterVertically
          ) {
            Icon(
              imageVector = Icons.Default.Place,
              contentDescription = null,
              tint = PolishPrimary,
              modifier = Modifier.size(14.dp)
            )
            Spacer(modifier = Modifier.width(3.dp))
            Text(
              text = plant.location.ifBlank { stringResource(id = R.string.plant_no_location) },
              fontSize = 12.sp,
              color = SoftGray
            )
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
          QuickActionButton(emoji = "💧", onClick = { onQuickAction("Riego 💧") }, bgTint = Color(0xFF3A6931))
          QuickActionButton(emoji = "🧪", onClick = { onQuickAction("Abonado 🧪") }, bgTint = Color(0xFFC85A32))
          QuickActionButton(emoji = "✂️", onClick = { onQuickAction("Poda ✂️") }, bgTint = Color(0xFFD97706))
        }

        Row(
          horizontalArrangement = Arrangement.spacedBy(4.dp),
          verticalAlignment = Alignment.CenterVertically
        ) {
          // Asistente IA Button
          TextButton(
            onClick = onAiAdvice,
            contentPadding = PaddingValues(horizontal = 8.dp, vertical = 2.dp),
            colors = ButtonDefaults.textButtonColors(contentColor = PolishPrimary),
            modifier = Modifier.testTag("ai_advice_button_${plant.id}")
          ) {
            Icon(Icons.Default.Android, contentDescription = null, modifier = Modifier.size(14.dp))
            Spacer(modifier = Modifier.width(4.dp))
            Text(stringResource(id = R.string.btn_ai_advice), fontSize = 12.sp, fontWeight = FontWeight.Bold)
          }

          // Action button for Custom work logging
          TextButton(
            onClick = onAddCustomLog,
            contentPadding = PaddingValues(horizontal = 8.dp, vertical = 2.dp),
            colors = ButtonDefaults.textButtonColors(contentColor = PolishPrimary)
          ) {
            Icon(Icons.Default.Assignment, contentDescription = null, modifier = Modifier.size(14.dp))
            Spacer(modifier = Modifier.width(4.dp))
            Text(stringResource(id = R.string.btn_advanced_details), fontSize = 12.sp, fontWeight = FontWeight.Bold)
          }
        }
      }
    }
  }
}

@Composable
fun QuickActionButton(
  emoji: String,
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
    Text(emoji, fontSize = 16.sp)
  }
}

// ---------------- DIALOGS IMPLEMENTATION ----------------

@Composable
fun AddPlantDialog(
  onDismiss: () -> Unit,
  onConfirm: (String, String, String, String, String) -> Unit
) {
  var name by remember { mutableStateOf("") }
  var type by remember { mutableStateOf("") }
  var location by remember { mutableStateOf("") }
  var notes by remember { mutableStateOf("") }
  var selectedEmoji by remember { mutableStateOf("🪴") }

  val emojiOptions = listOf("🪴", "🌿", "🌵", "🌸", "🌻", "🍀", "🌴", "🍁", "🍅", "🌶️", "🍋", "🍊")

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

        // Emoji Grid Picker
        Column {
          Text(
            text = stringResource(id = R.string.dialog_add_plant_emoji_label),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.padding(bottom = 6.dp)
          )
          
          LazyRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            contentPadding = PaddingValues(vertical = 4.dp),
            modifier = Modifier.fillMaxWidth()
          ) {
            items(emojiOptions) { emoji ->
              val isSelected = emoji == selectedEmoji
              Box(
                modifier = Modifier
                  .size(38.dp)
                  .clip(RoundedCornerShape(8.dp))
                  .background(
                    if (isSelected) PolishAccent else Color.Transparent
                  )
                  .border(
                    width = 1.dp,
                    color = if (isSelected) PolishPrimary else Color.LightGray.copy(alpha = 0.5f),
                    shape = RoundedCornerShape(8.dp)
                  )
                  .clickable { selectedEmoji = emoji },
                contentAlignment = Alignment.Center
              ) {
                Text(emoji, fontSize = 20.sp)
              }
            }
          }
        }

        OutlinedTextField(
          value = name,
          onValueChange = { name = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_name_label), fontSize = 13.sp) },
          placeholder = { Text(stringResource(id = R.string.dialog_add_plant_name_placeholder)) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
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
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        OutlinedTextField(
          value = location,
          onValueChange = { location = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_location_label), fontSize = 13.sp) },
          singleLine = true,
          shape = RoundedCornerShape(12.dp),
          modifier = Modifier.fillMaxWidth(),
          colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = PolishPrimary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
          )
        )

        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_plant_notes_label), fontSize = 13.sp) },
          maxLines = 3,
          shape = RoundedCornerShape(12.dp),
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
                onConfirm(name, type, location, selectedEmoji, notes)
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
  onConfirm: (Plant, String, String, Int) -> Unit
) {
  var selectedPlant by remember { mutableStateOf(preselectedPlant ?: plants.firstOrNull()) }
  var selectedTask by remember { mutableStateOf("Riego 💧") }
  var notes by remember { mutableStateOf("") }
  var rating by remember { mutableIntStateOf(5) } // Star health level

  var expandedPlantDropdown by remember { mutableStateOf(false) }

  val tasks = listOf("Riego 💧", "Abonado 🧪", "Poda ✂️", "Transplante 🪴", "Limpieza 🧼", "Otro 📝")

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

        // 1. Plant Selector
        Column {
          Text(
            text = stringResource(id = R.string.dialog_add_log_plant_label),
            fontSize = 12.sp,
            color = SoftGray,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.padding(bottom = 4.dp)
          )

          Box(modifier = Modifier.fillMaxWidth()) {
            OutlinedTextField(
              value = selectedPlant?.let { "${it.emoji} ${it.name}" } ?: "Selecciona una planta",
              onValueChange = {},
              readOnly = true,
              trailingIcon = { 
                Icon(
                  imageVector = Icons.Default.ArrowDropDown, 
                  contentDescription = stringResource(id = R.string.accessibility_dropdown_arrow),
                  modifier = Modifier.clickable { expandedPlantDropdown = true }
                ) 
              },
              shape = RoundedCornerShape(12.dp),
              modifier = Modifier
                .fillMaxWidth()
                .clickable { expandedPlantDropdown = true },
              colors = OutlinedTextFieldDefaults.colors(
                focusedBorderColor = PolishPrimary,
                unfocusedBorderColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)
              )
            )
            
            DropdownMenu(
              expanded = expandedPlantDropdown,
              onDismissRequest = { expandedPlantDropdown = false },
              modifier = Modifier.fillMaxWidth()
            ) {
              plants.forEach { plant ->
                DropdownMenuItem(
                  text = { Text("${plant.emoji} ${plant.name}") },
                  onClick = {
                    selectedPlant = plant
                    expandedPlantDropdown = false
                  }
                )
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
            items(tasks) { task ->
              val isSelected = task == selectedTask
              Surface(
                shape = RoundedCornerShape(12.dp),
                color = if (isSelected) PolishAccent else Color.Transparent,
                border = BorderStroke(
                  width = 1.dp,
                  color = if (isSelected) PolishPrimary else Color.LightGray.copy(alpha = 0.5f)
                ),
                modifier = Modifier
                  .clickable { selectedTask = task }
                  .padding(vertical = 4.dp)
              ) {
                Text(
                  text = task,
                  fontSize = 13.sp,
                  fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                  color = if (isSelected) PolishOnAccent else MaterialTheme.colorScheme.onSurface,
                  modifier = Modifier.padding(horizontal = 14.dp, vertical = 6.dp)
                )
              }
            }
          }
        }

        // 3. Health rating selector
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
                  tint = if (isSelected) PolishTerracotta else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.4f),
                  modifier = Modifier.size(28.dp)
                )
              }
            }
          }
        }

        // 4. Notes Input
        OutlinedTextField(
          value = notes,
          onValueChange = { notes = it },
          label = { Text(stringResource(id = R.string.dialog_add_log_notes_label), fontSize = 13.sp) },
          placeholder = { Text(stringResource(id = R.string.dialog_add_log_notes_placeholder)) },
          maxLines = 3,
          shape = RoundedCornerShape(12.dp),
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
              selectedPlant?.let {
                onConfirm(it, selectedTask, notes, rating)
              }
            },
            enabled = selectedPlant != null,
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
