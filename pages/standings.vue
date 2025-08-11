<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading standings...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Error Loading Standings</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <button @click="loadStandings()" class="text-blue-600 hover:text-blue-800">
        Try Again
      </button>
    </div>

    <!-- Standings Content -->
    <div v-else-if="standingsData">
      <div class="mb-6">
        <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 class="text-3xl font-bold text-gray-900 mb-2">League Standings</h1>
            <p class="text-gray-600">{{ standingsData.season }} Season</p>
          </div>
          <div class="mt-4 sm:mt-0">
            <div class="bg-white rounded-lg shadow p-4">
              <label for="season-select" class="block text-sm font-medium text-gray-700 mb-2">
                Select Season:
              </label>
              <select 
                id="season-select"
                v-model="selectedSeason"
                @change="onSeasonChange"
                class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
              >
                <option v-for="year in availableSeasons" :key="year" :value="year">
                  {{ year }}
                </option>
              </select>
            </div>
          </div>
        </div>
      </div>

      <!-- Conference Tables -->
      <div class="space-y-8">
        <div v-for="(divisions, conferenceName) in standingsData.standings" :key="conferenceName" 
             class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-3" :class="conferenceName.toLowerCase().includes('afc') ? 'bg-blue-600' : 'bg-red-600'">
            <h2 class="text-xl font-semibold text-white">{{ conferenceName }}</h2>
          </div>
          
          <div v-for="(teams, divisionName) in divisions" :key="divisionName" class="border-b border-gray-200 last:border-b-0">
            <div class="px-6 py-3 bg-gray-50 border-b border-gray-200">
              <h3 class="text-lg font-medium text-gray-900">{{ divisionName }}</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Team</th>
                    <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">W</th>
                    <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">L</th>
                    <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider" v-if="teams.some(t => t.ties > 0)">T</th>
                    <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Win %</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(team, index) in teams" :key="team.teamId" 
                      class="hover:bg-gray-50">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <div class="flex items-center">
                        <div class="text-sm font-medium text-gray-900">{{ team.teamName }}</div>
                        <div class="text-sm text-gray-500 ml-2">({{ team.teamAbbrev }})</div>
                      </div>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-center font-medium text-gray-900">{{ team.wins }}</td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-center font-medium text-gray-900">{{ team.losses }}</td>
                    <td v-if="teams.some(t => t.ties > 0)" class="px-4 py-3 whitespace-nowrap text-sm text-center font-medium text-gray-900">{{ team.ties }}</td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-center text-gray-500">{{ team.winPercentage }}%</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>

      <!-- Power Rankings -->
      <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-2xl font-semibold text-gray-900 text-center">Power Rankings</h2>
        </div>
        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Rank</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Team</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Average<br>Offense</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Average<br>Defense</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Average<br>Total</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Last<br>Year</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Change</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">SOS<br>Record</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">SOS<br>Points</th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-for="team in standingsData.powerRankings" :key="team.teamId" class="hover:bg-gray-50">
                <td class="px-4 py-3 whitespace-nowrap text-sm text-center font-medium text-gray-900">{{ team.rank }}</td>
                <td class="px-4 py-3 whitespace-nowrap text-sm font-medium text-blue-600 hover:text-blue-800">
                  {{ team.teamAbbrev }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right" 
                    :class="team.isHighestOffense ? 'font-bold bg-blue-50' : 'text-gray-900'">
                  {{ team.averageOffense }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right"
                    :class="team.isHighestDefense ? 'font-bold bg-blue-50' : 'text-gray-900'">
                  {{ team.averageDefense }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right font-medium"
                    :class="team.isHighestTotal ? 'font-bold bg-blue-50' : 'text-gray-900'">
                  {{ team.averageTotal }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right text-gray-500">{{ team.lastAverage }}</td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right font-medium"
                    :class="parseFloat(team.change) >= 0 ? 'text-green-600' : 'text-red-600'">
                  {{ parseFloat(team.change) >= 0 ? '+' : '' }}{{ team.change }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right text-gray-500">{{ team.sosRecord }}</td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-right text-gray-500">{{ team.sosPoints }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- Legend -->
    <div class="mt-6 bg-gray-50 rounded-lg p-4">
        <h3 class="text-sm font-medium text-gray-900 mb-2">Power Rankings Notes</h3>
        <div class="text-sm text-gray-600 space-y-1">
          <div><strong>SOS Record:</strong> Average winning percentage of opponents</div>
          <div><strong>SOS Points:</strong> Average points scored by opponents</div>
          <div><strong>Highlighted values:</strong> Highest offense, defense, and total averages</div>
        </div>
      </div>
    </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

// Reactive data
const standingsData = ref(null)
const loading = ref(true)
const error = ref('')
const selectedSeason = ref(new Date().getFullYear())
const availableSeasons = ref([])

// Generate available seasons (current year and previous years)
const generateAvailableSeasons = () => {
  const currentYear = new Date().getFullYear()
  const seasons = []
  
  // Add current year and previous 10 years
  for (let year = currentYear; year >= currentYear - 10; year--) {
    seasons.push(year)
  }
  
  availableSeasons.value = seasons
}

// Load standings data from API
const loadStandings = async (season = null) => {
  try {
    loading.value = true
    error.value = ''
    
    const targetSeason = season || selectedSeason.value
    console.log('Fetching standings data for season:', targetSeason)
    
    const url = `/api/standings${targetSeason ? `?season=${targetSeason}` : ''}`
    const response = await $fetch(url)
    
    if (response.success) {
      standingsData.value = response.data
      
      console.log('Standings data loaded successfully:', {
        season: response.data.season,
        conferences: Object.keys(response.data.standings).length,
        powerRankings: response.data.powerRankings.length
      })
    } else {
      error.value = 'Failed to load standings data'
    }
  } catch (err) {
    console.error('Error loading standings data:', err)
    error.value = 'Error loading standings data'
  } finally {
    loading.value = false
  }
}

// Handle season change
const onSeasonChange = () => {
  console.log('Season changed to:', selectedSeason.value)
  loadStandings(selectedSeason.value)
}

// Initialize data on mount
onMounted(() => {
  generateAvailableSeasons()
  loadStandings()
})

// Page meta
definePageMeta({
  title: 'League Standings'
})
</script>