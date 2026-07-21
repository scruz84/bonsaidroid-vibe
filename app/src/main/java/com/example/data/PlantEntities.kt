package com.example.data

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "plants")
data class Plant(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val name: String,
    val type: String,
    val location: String,
    val emoji: String,
    val addedDate: Long = System.currentTimeMillis(),
    val notes: String = ""
)

@Entity(tableName = "work_logs")
data class PlantWorkLog(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val plantId: Int,
    val plantName: String,
    val taskType: String, // "Riego", "Abonado", "Poda", "Transplante", "Limpieza", "Otro"
    val workDate: Long = System.currentTimeMillis(),
    val notes: String = "",
    val rating: Int = 5 // 1-5 health level
)
