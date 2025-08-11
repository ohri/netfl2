<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading box score...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Error Loading Box Score</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <button @click="loadBoxScore()" class="text-blue-600 hover:text-blue-800">
        Try Again
      </button>
    </div>

    <!-- Box Score Content -->
    <div v-else-if="boxScoreData">
      <!-- Header -->
      <div class="mb-6">
        <div class="flex items-center justify-between">
          <div>
            <h1 class="text-3xl font-bold text-gray-900 mb-2">Box Score</h1>
            <p class="text-gray-600">Week {{ boxScoreData.week }} - {{ formatGameDate(boxScoreData.gameTime) }}</p>
          </div>
          <NuxtLink to="/schedule" class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md">
            Back to Schedule
          </NuxtLink>
        </div>
      </div>

      <!-- Game Summary -->
      <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
        <div class="px-6 py-4 bg-blue-600">
          <h2 class="text-xl font-semibold text-white">Game Summary</h2>
        </div>
        <div class="p-6">
          <div class="overflow-x-auto">
            <table class="min-w-full">
              <thead>
                <tr class="bg-gray-50">
                  <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Team</th>
                  <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Offense</th>
                  <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Defense</th>
                  <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Total</th>
                  <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Score</th>
                </tr>
              </thead>
              <tbody class="bg-white divide-y divide-gray-200">
                <!-- Away Team -->
                <tr>
                  <td class="px-4 py-4 whitespace-nowrap">
                    <div class="flex items-center">
                      <div class="text-sm text-gray-500">Away</div>
                      <div class="ml-4 text-sm font-medium text-gray-900">{{ boxScoreData.awayTeam.name }}</div>
                    </div>
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.awayTeam.offense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.awayTeam.defense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.awayTeam.offense + boxScoreData.awayTeam.defense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-lg font-bold text-gray-900">
                    {{ boxScoreData.awayTeam.score }}
                  </td>
                </tr>
                <!-- Home Team -->
                <tr>
                  <td class="px-4 py-4 whitespace-nowrap">
                    <div class="flex items-center">
                      <div class="text-sm text-gray-500">Home</div>
                      <div class="ml-4 text-sm font-medium text-gray-900">{{ boxScoreData.homeTeam.name }}</div>
                    </div>
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.homeTeam.offense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.homeTeam.defense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-sm text-gray-900">
                    {{ boxScoreData.homeTeam.offense + boxScoreData.homeTeam.defense }}
                  </td>
                  <td class="px-4 py-4 whitespace-nowrap text-center text-lg font-bold text-gray-900">
                    {{ boxScoreData.homeTeam.score }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Player Statistics -->
      <div class="grid gap-6 lg:grid-cols-2">
        <!-- Home Team Players -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-4 bg-blue-600">
            <h3 class="text-lg font-semibold text-white">{{ boxScoreData.homeTeam.name }}</h3>
          </div>
          <div class="overflow-x-auto">
            <table class="min-w-full">
              <thead class="bg-gray-50">
                <tr>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Player</th>
                  <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Points</th>
                </tr>
              </thead>
              <tbody class="bg-white">
                <!-- Offensive Players -->
                <tr v-if="getOffensivePlayers(boxScoreData.homeTeam.players).length > 0">
                  <td colspan="3" class="px-3 py-2 bg-green-50 border-t border-green-200">
                    <div class="text-xs font-semibold text-green-800 uppercase tracking-wider">Offense</div>
                  </td>
                </tr>
                <tr v-for="(player, index) in getOffensivePlayers(boxScoreData.homeTeam.players)" :key="`off-${index}`"
                    :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                  <td class="px-3 py-2 whitespace-nowrap">
                    <span class="text-xs" :class="getStatusClass(player.status)">
                      {{ getStatusLabel(player.status) }}
                    </span>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap">
                    <div class="text-sm font-medium">
                      <NuxtLink 
                        v-if="player.id" 
                        :to="`/players/${player.id}`"
                        class="text-blue-600 hover:text-blue-800 hover:underline"
                      >
                        {{ player.name }}
                      </NuxtLink>
                      <span v-else class="text-gray-900">{{ player.name }}</span>
                      <span v-if="player.isHeadBack" class="text-blue-600 ml-1 font-bold">[HB]</span>
                    </div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-right text-sm font-medium text-gray-900">
                    {{ player.points }}
                  </td>
                </tr>
                
                <!-- Defensive Players -->
                <tr v-if="getDefensivePlayers(boxScoreData.homeTeam.players).length > 0">
                  <td colspan="3" class="px-3 py-2 bg-red-50 border-t border-red-200">
                    <div class="text-xs font-semibold text-red-800 uppercase tracking-wider">Defense</div>
                  </td>
                </tr>
                <tr v-for="(player, index) in getDefensivePlayers(boxScoreData.homeTeam.players)" :key="`def-${index}`"
                    :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                  <td class="px-3 py-2 whitespace-nowrap">
                    <span class="text-xs" :class="getStatusClass(player.status)">
                      {{ getStatusLabel(player.status) }}
                    </span>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap">
                    <div class="text-sm font-medium">
                      <NuxtLink 
                        v-if="player.id" 
                        :to="`/players/${player.id}`"
                        class="text-blue-600 hover:text-blue-800 hover:underline"
                      >
                        {{ player.name }}
                      </NuxtLink>
                      <span v-else class="text-gray-900">{{ player.name }}</span>
                    </div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-right text-sm font-medium text-gray-900">
                    {{ player.points }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Away Team Players -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-4 bg-red-600">
            <h3 class="text-lg font-semibold text-white">{{ boxScoreData.awayTeam.name }}</h3>
          </div>
          <div class="overflow-x-auto">
            <table class="min-w-full">
              <thead class="bg-gray-50">
                <tr>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Player</th>
                  <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Points</th>
                </tr>
              </thead>
              <tbody class="bg-white">
                <!-- Offensive Players -->
                <tr v-if="getOffensivePlayers(boxScoreData.awayTeam.players).length > 0">
                  <td colspan="3" class="px-3 py-2 bg-green-50 border-t border-green-200">
                    <div class="text-xs font-semibold text-green-800 uppercase tracking-wider">Offense</div>
                  </td>
                </tr>
                <tr v-for="(player, index) in getOffensivePlayers(boxScoreData.awayTeam.players)" :key="`off-${index}`"
                    :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                  <td class="px-3 py-2 whitespace-nowrap">
                    <span class="text-xs" :class="getStatusClass(player.status)">
                      {{ getStatusLabel(player.status) }}
                    </span>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap">
                    <div class="text-sm font-medium">
                      <NuxtLink 
                        v-if="player.id" 
                        :to="`/players/${player.id}`"
                        class="text-blue-600 hover:text-blue-800 hover:underline"
                      >
                        {{ player.name }}
                      </NuxtLink>
                      <span v-else class="text-gray-900">{{ player.name }}</span>
                      <span v-if="player.isHeadBack" class="text-blue-600 ml-1 font-bold">[HB]</span>
                    </div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-right text-sm font-medium text-gray-900">
                    {{ player.points }}
                  </td>
                </tr>
                
                <!-- Defensive Players -->
                <tr v-if="getDefensivePlayers(boxScoreData.awayTeam.players).length > 0">
                  <td colspan="3" class="px-3 py-2 bg-red-50 border-t border-red-200">
                    <div class="text-xs font-semibold text-red-800 uppercase tracking-wider">Defense</div>
                  </td>
                </tr>
                <tr v-for="(player, index) in getDefensivePlayers(boxScoreData.awayTeam.players)" :key="`def-${index}`"
                    :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                  <td class="px-3 py-2 whitespace-nowrap">
                    <span class="text-xs" :class="getStatusClass(player.status)">
                      {{ getStatusLabel(player.status) }}
                    </span>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap">
                    <div class="text-sm font-medium">
                      <NuxtLink 
                        v-if="player.id" 
                        :to="`/players/${player.id}`"
                        class="text-blue-600 hover:text-blue-800 hover:underline"
                      >
                        {{ player.name }}
                      </NuxtLink>
                      <span v-else class="text-gray-900">{{ player.name }}</span>
                    </div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-right text-sm font-medium text-gray-900">
                    {{ player.points }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Game Recap -->
      <div v-if="boxScoreData.recap" class="mt-6 bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 bg-gray-600">
          <h3 class="text-lg font-semibold text-white">Game Recap</h3>
        </div>
        <div class="p-6">
          <div class="text-sm text-gray-700 leading-relaxed" v-html="boxScoreData.recap"></div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed, watch } from 'vue'

// Set page title
useHead({
  title: 'Box Score - NetFL'
})

// Get game ID from query params
const route = useRoute()
const gameId = computed(() => route.query.gameId)

// Reactive data
const boxScoreData = ref(null)
const loading = ref(true)
const error = ref(null)

// Load box score data
const loadBoxScore = async () => {
  if (!gameId.value) {
    error.value = 'No game ID provided'
    loading.value = false
    return
  }

  loading.value = true
  error.value = null
  
  try {
    console.log('Loading box score for gameId:', gameId.value)
    
    // Call the real API endpoint
    const response = await $fetch(`/api/schedule/boxscore?gameId=${gameId.value}`)
    
    if (response.success) {
      boxScoreData.value = response.data
      console.log('Box score data loaded:', response.data)
    } else {
      error.value = 'Failed to load box score data'
    }
  } catch (err) {
    error.value = 'Failed to load box score. Please try again.'
    console.error('Error loading box score:', err)
  } finally {
    loading.value = false
  }
}

// Format game date
const formatGameDate = (gameTime) => {
  if (!gameTime) return 'Unknown Date'
  const date = new Date(gameTime)
  return date.toLocaleDateString('en-US', { 
    weekday: 'long',
    year: 'numeric',
    month: 'long', 
    day: 'numeric'
  })
}

// Helper functions for organizing players
const getOffensivePlayers = (players) => {
  return players.filter(p => p.type === 'O')
}

const getDefensivePlayers = (players) => {
  return players.filter(p => p.type === 'D')
}

const getStatusLabel = (status) => {
  const statusMap = {
    'S': 'Start',
    'B': 'Backup', 
    'I': 'Inactive',
    'O': 'Off',
    'D': 'Def'
  }
  return statusMap[status] || status
}

const getStatusClass = (status) => {
  const statusClasses = {
    'S': 'text-green-600 font-semibold',     // Starter - green
    'B': 'text-yellow-600 font-medium',     // Backup - yellow
    'I': 'text-red-600',                    // Inactive - red
    'O': 'text-green-600 font-semibold',    // Offense - green
    'D': 'text-green-600 font-semibold'     // Defense - green
  }
  return statusClasses[status] || 'text-gray-600'
}


// Load data on component mount
onMounted(() => {
  loadBoxScore()
})

// Watch for route changes
watch(() => gameId.value, () => {
  if (gameId.value) {
    loadBoxScore()
  }
})
</script>