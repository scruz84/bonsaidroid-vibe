package org.bergidum.bonsaidroid.ui

import android.app.Application
import android.content.Context
import org.bergidum.bonsaidroid.R
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import org.bergidum.bonsaidroid.data.Plant
import org.bergidum.bonsaidroid.data.PlantDatabase
import org.bergidum.bonsaidroid.data.PlantPhoto
import org.bergidum.bonsaidroid.data.PlantRepository
import org.bergidum.bonsaidroid.data.PlantWorkLog
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import org.bergidum.bonsaidroid.ui.theme.ThemeMode
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.google.firebase.perf.FirebasePerformance

enum class AppLanguage(val code: String) {
    SYSTEM(""),
    SPANISH("es"),
    ENGLISH("en"),
    FRENCH("fr"),
    ITALIAN("it")
}

class PlantViewModel(application: Application) : AndroidViewModel(application) {
    private val repository: PlantRepository
    private val prefs = application.getSharedPreferences("bonsaidroid_settings", Context.MODE_PRIVATE)

    val allPlants: StateFlow<List<Plant>>
    val allWorkLogs: StateFlow<List<PlantWorkLog>>

    // App Theme State
    val themeMode = MutableStateFlow(getSavedThemeMode())

    private fun getSavedThemeMode(): ThemeMode {
        val saved = prefs.getString("key_theme_mode", ThemeMode.SYSTEM.name)
        return try {
            ThemeMode.valueOf(saved ?: ThemeMode.SYSTEM.name)
        } catch (e: Exception) {
            ThemeMode.SYSTEM
        }
    }

    fun setThemeMode(mode: ThemeMode) {
        themeMode.value = mode
        prefs.edit().putString("key_theme_mode", mode.name).apply()
    }

    // App Language State
    val appLanguage = MutableStateFlow(getSavedAppLanguage())

    private fun getSavedAppLanguage(): AppLanguage {
        val saved = prefs.getString("key_app_language", AppLanguage.SYSTEM.name)
        return try {
            AppLanguage.valueOf(saved ?: AppLanguage.SYSTEM.name)
        } catch (e: Exception) {
            AppLanguage.SYSTEM
        }
    }

    fun setAppLanguage(language: AppLanguage) {
        appLanguage.value = language
        prefs.edit().putString("key_app_language", language.name).apply()
    }

    // Anonymous Telemetry (Performance & Crashlytics) State
    val isTelemetryEnabled = MutableStateFlow(getSavedTelemetryEnabled())

    private fun getSavedTelemetryEnabled(): Boolean {
        return prefs.getBoolean("key_telemetry_enabled", true)
    }

    fun setTelemetryEnabled(enabled: Boolean) {
        isTelemetryEnabled.value = enabled
        prefs.edit().putBoolean("key_telemetry_enabled", enabled).apply()
        updateFirebaseTelemetry(enabled)
    }

    private fun updateFirebaseTelemetry(enabled: Boolean) {
        try {
            FirebaseCrashlytics.getInstance().setCrashlyticsCollectionEnabled(enabled)
            FirebasePerformance.getInstance().isPerformanceCollectionEnabled = enabled
        } catch (e: Exception) {
            // Firebase might not be fully initialized in testing or certain situations, ignore safely
        }
    }

    // Search and filter queries
    val searchQuery = MutableStateFlow("")
    val filterTaskType = MutableStateFlow<String?>(null)
    val filterPlantId = MutableStateFlow<Int?>(null)

    init {
        val database = PlantDatabase.getDatabase(application)
        repository = PlantRepository(database.plantDao())
        
        allPlants = repository.allPlants.stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
        )
        
        allWorkLogs = repository.allWorkLogs.stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
        )

        // Apply saved telemetry collection settings on start
        updateFirebaseTelemetry(isTelemetryEnabled.value)
    }

    // Filtered lists of work logs based on user search, task type, or specific plant selection
    val filteredWorkLogs: StateFlow<List<PlantWorkLog>> = combine(
        allWorkLogs,
        searchQuery,
        filterTaskType,
        filterPlantId
    ) { logs, query, task, plantId ->
        logs.filter { log ->
            val matchesQuery = query.isEmpty() ||
                    log.plantName.contains(query, ignoreCase = true) ||
                    log.notes.contains(query, ignoreCase = true) ||
                    log.taskType.contains(query, ignoreCase = true)
            val matchesTask = task == null || log.taskType == task ||
                    org.bergidum.bonsaidroid.data.WorkTaskType.fromString(log.taskType) == org.bergidum.bonsaidroid.data.WorkTaskType.fromString(task)
            val matchesPlant = plantId == null || log.plantId == plantId
            matchesQuery && matchesTask && matchesPlant
        }
    }
    .stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = emptyList()
    )

    fun addPlant(
        name: String,
        type: String,
        location: String,
        emoji: String,
        acquiredDate: Long = System.currentTimeMillis(),
        notes: String
    ) {
        viewModelScope.launch {
            repository.insertPlant(
                Plant(
                    name = name.trim(),
                    type = type.trim(),
                    location = location.trim(),
                    emoji = emoji.ifBlank { "🪴" },
                    acquiredDate = acquiredDate,
                    notes = notes.trim()
                )
            )
        }
    }

    fun updatePlant(plant: Plant) {
        viewModelScope.launch {
            repository.updatePlant(plant)
        }
    }

    fun updatePlantProfilePhoto(plantId: Int, imageUri: String?) {
        viewModelScope.launch {
            val currentPlant = repository.getPlantById(plantId)
            if (currentPlant != null) {
                repository.updatePlant(currentPlant.copy(profileImageUri = imageUri))
            }
        }
    }

    fun updateWorkLog(log: PlantWorkLog) {
        viewModelScope.launch {
            repository.updateWorkLog(log)
        }
    }

    fun updatePlantPhoto(photo: PlantPhoto) {
        viewModelScope.launch {
            repository.updatePlantPhoto(photo)
        }
    }

    fun deletePlant(plantId: Int) {
        viewModelScope.launch {
            repository.deletePlant(plantId)
            // Reset filters if the filtered plant was deleted
            if (filterPlantId.value == plantId) {
                filterPlantId.value = null
            }
        }
    }

    fun addWorkLog(
        plantId: Int,
        plantName: String,
        taskType: String,
        notes: String,
        rating: Int,
        workDate: Long = System.currentTimeMillis()
    ) {
        viewModelScope.launch {
            repository.insertWorkLog(
                PlantWorkLog(
                    plantId = plantId,
                    plantName = plantName,
                    taskType = taskType,
                    workDate = workDate,
                    notes = notes.trim(),
                    rating = rating
                )
            )
        }
    }

    fun addWorkLogsForPlants(
        plants: List<Plant>,
        taskType: String,
        notes: String,
        rating: Int,
        workDate: Long = System.currentTimeMillis()
    ) {
        viewModelScope.launch {
            plants.forEach { plant ->
                repository.insertWorkLog(
                    PlantWorkLog(
                        plantId = plant.id,
                        plantName = plant.name,
                        taskType = taskType,
                        workDate = workDate,
                        notes = notes.trim(),
                        rating = rating
                    )
                )
            }
        }
    }

    fun deleteWorkLog(logId: Int) {
        viewModelScope.launch {
            repository.deleteWorkLog(logId)
        }
    }

    fun clearAllData(onSuccess: () -> Unit) {
        viewModelScope.launch {
            repository.clearAllData()
            // Reset filters
            filterPlantId.value = null
            filterTaskType.value = null
            onSuccess()
        }
    }

    fun exportBackup(): String {
        val root = JSONObject()
        root.put("version", 1)
        
        val plantsArray = JSONArray()
        allPlants.value.forEach { plant ->
            val p = JSONObject()
            p.put("id", plant.id)
            p.put("name", plant.name)
            p.put("type", plant.type)
            p.put("location", plant.location)
            p.put("emoji", plant.emoji)
            p.put("addedDate", plant.addedDate)
            p.put("acquiredDate", plant.acquiredDate)
            if (plant.profileImageUri != null) {
                p.put("profileImageUri", plant.profileImageUri)
            }
            p.put("notes", plant.notes)
            plantsArray.put(p)
        }
        root.put("plants", plantsArray)
        
        val logsArray = JSONArray()
        allWorkLogs.value.forEach { log ->
            val l = JSONObject()
            l.put("id", log.id)
            l.put("plantId", log.plantId)
            l.put("plantName", log.plantName)
            l.put("taskType", log.taskType)
            l.put("workDate", log.workDate)
            l.put("notes", log.notes)
            l.put("rating", log.rating)
            logsArray.put(l)
        }
        root.put("work_logs", logsArray)
        
        return root.toString(2)
    }

    fun importBackup(jsonString: String, onSuccess: () -> Unit, onError: (String) -> Unit) {
        viewModelScope.launch {
            try {
                val root = JSONObject(jsonString)
                val plantsArray = root.getJSONArray("plants")
                val logsArray = root.getJSONArray("work_logs")
                
                // Keep a map of old plant ID -> new plant ID
                val plantIdMap = mutableMapOf<Int, Int>()
                
                for (i in 0 until plantsArray.length()) {
                    val p = plantsArray.getJSONObject(i)
                    val oldId = p.getInt("id")
                    val name = p.getString("name")
                    val type = p.optString("type", "")
                    val location = p.optString("location", "")
                    val emoji = p.optString("emoji", "🪴")
                    val addedDate = p.optLong("addedDate", System.currentTimeMillis())
                    val acquiredDate = p.optLong("acquiredDate", addedDate)
                    val profileImageUri = if (p.has("profileImageUri") && !p.isNull("profileImageUri")) p.getString("profileImageUri") else null
                    val notes = p.optString("notes", "")
                    
                    val newId = repository.insertPlant(
                        Plant(
                            name = name,
                            type = type,
                            location = location,
                            emoji = emoji,
                            addedDate = addedDate,
                            acquiredDate = acquiredDate,
                            profileImageUri = profileImageUri,
                            notes = notes
                        )
                    )
                    plantIdMap[oldId] = newId.toInt()
                }
                
                for (j in 0 until logsArray.length()) {
                    val l = logsArray.getJSONObject(j)
                    val oldPlantId = l.getInt("plantId")
                    val plantName = l.getString("plantName")
                    val taskType = l.getString("taskType")
                    val workDate = l.optLong("workDate", System.currentTimeMillis())
                    val notes = l.optString("notes", "")
                    val rating = l.optInt("rating", 5)
                    
                    val newPlantId = plantIdMap[oldPlantId] ?: oldPlantId
                    
                    repository.insertWorkLog(
                        PlantWorkLog(
                            plantId = newPlantId,
                            plantName = plantName,
                            taskType = taskType,
                            workDate = workDate,
                            notes = notes,
                            rating = rating
                        )
                    )
                }
                
                onSuccess()
            } catch (e: Exception) {
                onError(e.localizedMessage ?: getApplication<Application>().getString(R.string.error_unknown))
            }
        }
    }

    // --- Plant Photos Evolution Support ---
    fun getPhotosForPlant(plantId: Int): kotlinx.coroutines.flow.Flow<List<PlantPhoto>> {
        return repository.getPhotosByPlant(plantId)
    }

    fun addPlantPhoto(plantId: Int, imageUri: String, notes: String, addedDate: Long = System.currentTimeMillis()) {
        viewModelScope.launch {
            repository.insertPlantPhoto(
                PlantPhoto(
                    plantId = plantId,
                    imageUri = imageUri,
                    notes = notes.trim(),
                    addedDate = addedDate
                )
            )
        }
    }

    fun deletePlantPhoto(photoId: Int) {
        viewModelScope.launch {
            repository.deletePlantPhoto(photoId)
        }
    }
}
