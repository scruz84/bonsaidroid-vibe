package com.example.ui

import android.app.Application
import android.content.Context
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.Plant
import com.example.data.PlantDatabase
import com.example.data.PlantRepository
import com.example.data.PlantWorkLog
import com.google.ai.client.generativeai.GenerativeModel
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

class PlantViewModel(application: Application) : AndroidViewModel(application) {
    private val repository: PlantRepository

    val allPlants: StateFlow<List<Plant>>
    val allWorkLogs: StateFlow<List<PlantWorkLog>>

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
            val matchesTask = task == null || log.taskType == task
            val matchesPlant = plantId == null || log.plantId == plantId
            matchesQuery && matchesTask && matchesPlant
        }
    }
    .stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = emptyList()
    )

    fun addPlant(name: String, type: String, location: String, emoji: String, notes: String) {
        viewModelScope.launch {
            repository.insertPlant(
                Plant(
                    name = name.trim(),
                    type = type.trim(),
                    location = location.trim(),
                    emoji = emoji.ifBlank { "🪴" },
                    notes = notes.trim()
                )
            )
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

    fun addWorkLog(plantId: Int, plantName: String, taskType: String, notes: String, rating: Int) {
        viewModelScope.launch {
            repository.insertWorkLog(
                PlantWorkLog(
                    plantId = plantId,
                    plantName = plantName,
                    taskType = taskType,
                    notes = notes.trim(),
                    rating = rating
                )
            )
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
                    val notes = p.optString("notes", "")
                    
                    val newId = repository.insertPlant(
                        Plant(
                            name = name,
                            type = type,
                            location = location,
                            emoji = emoji,
                            addedDate = addedDate,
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
                onError(e.localizedMessage ?: "Error desconocido")
            }
        }
    }

    // --- Gemini AI and Preferences Integration ---
    private val sharedPrefs = getApplication<Application>().getSharedPreferences("bonsaidroid_prefs", Context.MODE_PRIVATE)

    val aiResult = MutableStateFlow<String?>(null)
    val aiLoading = MutableStateFlow<Boolean>(false)
    val aiError = MutableStateFlow<String?>(null)

    fun getGeminiApiKey(): String {
        return sharedPrefs.getString("gemini_api_key", "") ?: ""
    }

    fun setGeminiApiKey(key: String) {
        sharedPrefs.edit().putString("gemini_api_key", key).apply()
    }

    fun isGeminiEnabled(): Boolean {
        return sharedPrefs.getBoolean("gemini_enabled", false)
    }

    fun setGeminiEnabled(enabled: Boolean) {
        sharedPrefs.edit().putBoolean("gemini_enabled", enabled).apply()
    }

    fun clearAiState() {
        aiResult.value = null
        aiLoading.value = false
        aiError.value = null
    }

    fun generateCareAdvice(plant: Plant, recentLogs: List<PlantWorkLog>) {
        val key = getGeminiApiKey()
        if (key.isBlank()) {
            aiError.value = "La clave API de Gemini no está configurada."
            return
        }

        viewModelScope.launch {
            aiLoading.value = true
            aiError.value = null
            aiResult.value = null
            try {
                val model = GenerativeModel(
                    modelName = "gemini-1.5-flash",
                    apiKey = key
                )

                val logsSummary = if (recentLogs.isEmpty()) {
                    "No hay registros previos de trabajos en la bitácora."
                } else {
                    recentLogs.take(5).joinToString("\n") { log ->
                        val formattedDate = SimpleDateFormat("dd/MM/yyyy", Locale.getDefault()).format(Date(log.workDate))
                        "- $formattedDate: ${log.taskType} (Salud: ${log.rating}/5) - ${log.notes}"
                    }
                }

                val systemLanguage = Locale.getDefault().displayLanguage

                val prompt = """
                    You are a botany expert and bonsai master.
                    I want to get a diagnosis and specific care advice for my plant:
                    - Name: ${plant.name}
                    - Species/Variety: ${if (plant.type.isBlank()) "No especificada" else plant.type}
                    - Location: ${if (plant.location.isBlank()) "No especificada" else plant.location}
                    - Owner's notes: ${plant.notes}

                    Last recorded tasks in the logbook:
                    $logsSummary

                    Please, respond in the user's system language, which is: $systemLanguage.
                    Format the response concisely and structured:
                    1. **Quick Diagnosis** (or translated equivalent in $systemLanguage): A short analysis of its current state based on history.
                    2. **Specific watering, fertilization, or pruning advice** (or translated equivalent in $systemLanguage): What to do next.
                    3. **A tip/curiosity** (or translated equivalent in $systemLanguage): An interesting fact about this species to help care for it better.

                    Keep the response friendly, short, professional, and optimized for a mobile card. Use clear bullet points.
                """.trimIndent()

                val response = model.generateContent(prompt)
                aiResult.value = response.text
            } catch (e: Exception) {
                aiError.value = e.localizedMessage ?: "Error al conectar con Gemini"
            } finally {
                aiLoading.value = false
            }
        }
    }
}
