package com.example.data

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import kotlinx.coroutines.flow.Flow

@Dao
interface PlantDao {
    @Query("SELECT * FROM plants ORDER BY name ASC")
    fun getAllPlants(): Flow<List<Plant>>

    @Query("SELECT * FROM plants WHERE id = :id LIMIT 1")
    suspend fun getPlantById(id: Int): Plant?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertPlant(plant: Plant): Long

    @Query("DELETE FROM plants WHERE id = :id")
    suspend fun deletePlantById(id: Int)

    @Query("SELECT * FROM work_logs ORDER BY workDate DESC")
    fun getAllWorkLogs(): Flow<List<PlantWorkLog>>

    @Query("SELECT * FROM work_logs WHERE plantId = :plantId ORDER BY workDate DESC")
    fun getWorkLogsByPlant(plantId: Int): Flow<List<PlantWorkLog>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertWorkLog(log: PlantWorkLog): Long

    @Query("DELETE FROM work_logs WHERE id = :id")
    suspend fun deleteWorkLogById(id: Int)

    @Query("DELETE FROM work_logs WHERE plantId = :plantId")
    suspend fun deleteWorkLogsByPlant(plantId: Int)

    @Query("DELETE FROM plants")
    suspend fun deleteAllPlants()

    @Query("DELETE FROM work_logs")
    suspend fun deleteAllWorkLogs()
}
