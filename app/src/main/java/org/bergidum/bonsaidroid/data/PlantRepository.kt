package org.bergidum.bonsaidroid.data

import kotlinx.coroutines.flow.Flow

class PlantRepository(private val plantDao: PlantDao) {
    val allPlants: Flow<List<Plant>> = plantDao.getAllPlants()
    val allWorkLogs: Flow<List<PlantWorkLog>> = plantDao.getAllWorkLogs()

    suspend fun getPlantById(id: Int): Plant? {
        return plantDao.getPlantById(id)
    }

    suspend fun insertPlant(plant: Plant): Long {
        return plantDao.insertPlant(plant)
    }

    suspend fun updatePlant(plant: Plant) {
        plantDao.updatePlant(plant)
    }

    suspend fun deletePlant(id: Int) {
        // Cascade delete work logs and photos
        plantDao.deleteWorkLogsByPlant(id)
        plantDao.deletePhotosByPlant(id)
        plantDao.deletePlantById(id)
    }

    suspend fun insertWorkLog(log: PlantWorkLog): Long {
        return plantDao.insertWorkLog(log)
    }

    suspend fun updateWorkLog(log: PlantWorkLog) {
        plantDao.updateWorkLog(log)
    }

    suspend fun deleteWorkLog(id: Int) {
        plantDao.deleteWorkLogById(id)
    }

    fun getPhotosByPlant(plantId: Int): Flow<List<PlantPhoto>> {
        return plantDao.getPhotosByPlant(plantId)
    }

    suspend fun insertPlantPhoto(photo: PlantPhoto): Long {
        return plantDao.insertPlantPhoto(photo)
    }

    suspend fun updatePlantPhoto(photo: PlantPhoto) {
        plantDao.updatePlantPhoto(photo)
    }

    suspend fun deletePlantPhoto(id: Int) {
        plantDao.deletePlantPhotoById(id)
    }

    suspend fun clearAllData() {
        plantDao.deleteAllWorkLogs()
        plantDao.deleteAllPlantPhotos()
        plantDao.deleteAllPlants()
    }
}
