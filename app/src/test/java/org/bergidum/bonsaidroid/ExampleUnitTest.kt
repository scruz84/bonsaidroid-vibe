package org.bergidum.bonsaidroid

import org.bergidum.bonsaidroid.data.BonsaiSpeciesRegistry
import org.junit.Assert.*
import org.junit.Test

/**
 * Example local unit test, which will execute on the development machine (host).
 *
 * See [testing documentation](http://d.android.com/tools/testing).
 */
class ExampleUnitTest {
  @Test
  fun addition_isCorrect() {
    assertEquals(4, 2 + 2)
  }

  @Test
  fun bonsaiSpeciesRegistry_isCorrectlyConfigured() {
    val speciesList = BonsaiSpeciesRegistry.speciesList

    // 1. Verify we have at least 30 species (user requested at least 30)
    assertTrue("Registry should have at least 30 species", speciesList.size >= 30)

    // 2. Validate names and monthly care maps for all registered species
    speciesList.forEach { species ->
      assertFalse("Common name should not be empty", species.commonName.isBlank())
      assertFalse("Scientific name should not be empty", species.scientificName.isBlank())
      assertTrue("Recommended months map must not be empty", species.recommendedMonths.isNotEmpty())

      // 3. Ensure all mapped months are valid (0 = Jan to 11 = Dec)
      species.recommendedMonths.forEach { (taskKey, monthSet) ->
        assertFalse("Task key should not be empty", taskKey.isBlank())
        monthSet.forEach { month ->
          assertTrue("Month value ($month) for task $taskKey in ${species.commonName} must be between 0 and 11", month in 0..11)
        }
      }

      // 4. Verify localized name resource is present and valid
      assertNotEquals("Species name resource ID should be valid", 0, species.nameRes)
    }
  }
}
