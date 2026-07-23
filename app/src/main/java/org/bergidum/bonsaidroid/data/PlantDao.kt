package org.bergidum.bonsaidroid.data

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

@Dao
interface PlantDao {
    @Query("SELECT * FROM plants ORDER BY name ASC")
    fun getAllPlants(): Flow<List<Plant>>

    @Query("SELECT * FROM plants WHERE id = :id LIMIT 1")
    suspend fun getPlantById(id: Int): Plant?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertPlant(plant: Plant): Long

    @Update
    suspend fun updatePlant(plant: Plant)

    @Query("DELETE FROM plants WHERE id = :id")
    suspend fun deletePlantById(id: Int)

    @Query("SELECT * FROM work_logs ORDER BY workDate DESC")
    fun getAllWorkLogs(): Flow<List<PlantWorkLog>>

    @Query("SELECT * FROM work_logs WHERE plantId = :plantId ORDER BY workDate DESC")
    fun getWorkLogsByPlant(plantId: Int): Flow<List<PlantWorkLog>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertWorkLog(log: PlantWorkLog): Long

    @Update
    suspend fun updateWorkLog(log: PlantWorkLog)

    @Query("DELETE FROM work_logs WHERE id = :id")
    suspend fun deleteWorkLogById(id: Int)

    @Query("DELETE FROM work_logs WHERE plantId = :plantId")
    suspend fun deleteWorkLogsByPlant(plantId: Int)

    @Query("DELETE FROM plants")
    suspend fun deleteAllPlants()

    @Query("DELETE FROM work_logs")
    suspend fun deleteAllWorkLogs()

    @Query("SELECT * FROM plant_photos WHERE plantId = :plantId ORDER BY addedDate DESC")
    fun getPhotosByPlant(plantId: Int): Flow<List<PlantPhoto>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertPlantPhoto(photo: PlantPhoto): Long

    @Update
    suspend fun updatePlantPhoto(photo: PlantPhoto)

    @Query("DELETE FROM plant_photos WHERE id = :id")
    suspend fun deletePlantPhotoById(id: Int)

    @Query("DELETE FROM plant_photos WHERE plantId = :plantId")
    suspend fun deletePhotosByPlant(plantId: Int)

    @Query("DELETE FROM plant_photos")
    suspend fun deleteAllPlantPhotos()
}
