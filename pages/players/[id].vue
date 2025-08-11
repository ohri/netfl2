<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading player details...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Player Not Found</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <NuxtLink to="/search" class="text-blue-600 hover:text-blue-800">
        Search for players
      </NuxtLink>
    </div>

    <!-- Player Details -->
    <div v-else-if="player" class="space-y-6">
      <!-- Header Section -->
      <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 bg-gradient-to-r from-blue-600 to-blue-700 text-white">
          <div class="flex items-center justify-between">
            <div>
              <h1 class="text-3xl font-bold">{{ player.name }}</h1>
              <div class="flex items-center space-x-4 mt-2">
                <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-white/20 text-white">
                  {{ player.position }}
                </span>
                <span class="text-blue-100">{{ player.nflTeam }}</span>
                <span v-if="player.jerseyNumber" class="text-blue-100">#{{ player.jerseyNumber }}</span>
              </div>
            </div>
            <div class="text-right">
              <div class="text-2xl font-bold">{{ player.averagePoints }}</div>
              <div class="text-sm text-blue-100">NetPPG</div>
            </div>
          </div>
        </div>
        
        <div class="px-6 py-4">
          <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            <!-- Team Information -->
            <div>
              <h3 class="text-lg font-semibold text-gray-900 mb-3">Team Information</h3>
              <dl class="space-y-2">
                <div>
                  <dt class="text-sm font-medium text-gray-500">Fantasy Team</dt>
                  <dd class="text-sm text-gray-900">{{ player.fantasyTeamName }}</dd>
                </div>
                <div>
                  <dt class="text-sm font-medium text-gray-500">NFL Team</dt>
                  <dd class="text-sm text-gray-900">{{ player.nflTeam }}</dd>
                </div>
                <div v-if="player.byeWeek">
                  <dt class="text-sm font-medium text-gray-500">Bye Week</dt>
                  <dd class="text-sm text-gray-900">Week {{ player.byeWeek }}</dd>
                </div>
                <div>
                  <dt class="text-sm font-medium text-gray-500">Status</dt>
                  <dd class="text-sm">
                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                          :class="getStatusBadgeClass(player.injuryStatus)">
                      {{ player.injuryStatus }}
                    </span>
                    <span v-if="player.isOnIR" class="ml-2 inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-red-100 text-red-800">
                      IR
                    </span>
                    <span v-if="player.isStarter" class="ml-2 inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-green-100 text-green-800">
                      Starter
                    </span>
                  </dd>
                </div>
              </dl>
            </div>
            
            <!-- Player Info -->
            <div>
              <h3 class="text-lg font-semibold text-gray-900 mb-3">Player Information</h3>
              <dl class="space-y-2">
                <div v-if="player.experience">
                  <dt class="text-sm font-medium text-gray-500">Experience</dt>
                  <dd class="text-sm text-gray-900">{{ player.experience }} years</dd>
                </div>
                <div v-if="player.height">
                  <dt class="text-sm font-medium text-gray-500">Height</dt>
                  <dd class="text-sm text-gray-900">{{ player.height }}</dd>
                </div>
                <div v-if="player.weight">
                  <dt class="text-sm font-medium text-gray-500">Weight</dt>
                  <dd class="text-sm text-gray-900">{{ player.weight }} lbs</dd>
                </div>
                <div v-if="player.college">
                  <dt class="text-sm font-medium text-gray-500">College</dt>
                  <dd class="text-sm text-gray-900">{{ player.college }}</dd>
                </div>
                <div v-if="player.birthDate">
                  <dt class="text-sm font-medium text-gray-500">Birth Date</dt>
                  <dd class="text-sm text-gray-900">{{ formatDate(player.birthDate) }}</dd>
                </div>
              </dl>
            </div>
            
            <!-- Season Statistics -->
            <div>
              <h3 class="text-lg font-semibold text-gray-900 mb-3">{{ player.currentSeason || 'Current' }} Season</h3>
              <dl class="space-y-2">
                <div>
                  <dt class="text-sm font-medium text-gray-500">Games Played</dt>
                  <dd class="text-sm text-gray-900">{{ player.games }}</dd>
                </div>
                <div>
                  <dt class="text-sm font-medium text-gray-500">Average Points</dt>
                  <dd class="text-sm text-gray-900 font-medium">{{ player.averagePoints }}</dd>
                </div>
                <div>
                  <dt class="text-sm font-medium text-gray-500">Total Points</dt>
                  <dd class="text-sm text-gray-900">{{ player.totalPoints }}</dd>
                </div>
                <div>
                  <dt class="text-sm font-medium text-gray-500">Std Deviation</dt>
                  <dd class="text-sm text-gray-900">{{ player.stddev }}</dd>
                </div>
                <div v-if="player.lastScore">
                  <dt class="text-sm font-medium text-gray-500">Last Score</dt>
                  <dd class="text-sm text-gray-900">{{ player.lastScore }}</dd>
                </div>
              </dl>
            </div>
          </div>
        </div>
      </div>

      <!-- Draft Information -->
      <div v-if="player.draftYear || player.draftRound" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-xl font-semibold text-gray-900">Draft Information</h2>
        </div>
        <div class="px-6 py-4">
          <dl class="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div v-if="player.draftYear">
              <dt class="text-sm font-medium text-gray-500">Draft Year</dt>
              <dd class="text-sm text-gray-900">{{ player.draftYear }}</dd>
            </div>
            <div v-if="player.draftRound">
              <dt class="text-sm font-medium text-gray-500">Round</dt>
              <dd class="text-sm text-gray-900">{{ player.draftRound }}</dd>
            </div>
            <div v-if="player.draftPosition">
              <dt class="text-sm font-medium text-gray-500">Overall Pick</dt>
              <dd class="text-sm text-gray-900">{{ player.draftPosition }}</dd>
            </div>
          </dl>
        </div>
      </div>

      <!-- Player History -->
      <div v-if="player.history && player.history.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-xl font-semibold text-gray-900">Transaction History</h2>
        </div>
        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Type</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Details</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Team</th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-for="(record, index) in player.history" :key="index" 
                  :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                  {{ formatDate(record.RECORDDATE) }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm font-medium text-gray-900">
                  {{ record.HISTORYTYPE }}
                </td>
                <td class="px-4 py-3 text-sm text-gray-700" v-html="record.NARRATIVE"></td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                  {{ record.TEAMABBREV }}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- Career Statistics -->
      <div v-if="player.careerStats && player.careerStats.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-xl font-semibold text-gray-900">Career Statistics</h2>
        </div>
        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Season</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Games</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Avg Points</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Std Dev</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Total Points</th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-for="(stat, index) in player.careerStats" :key="stat.SEASON" 
                  :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                <td class="px-4 py-3 whitespace-nowrap text-sm font-medium text-gray-900">
                  {{ stat.SEASON }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right">
                  {{ stat.GAMES }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right">
                  {{ formatNumber(stat.AVERAGEPOINTS, 1) }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500 text-right">
                  {{ formatNumber(stat.STDDEV, 1) }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm font-medium text-gray-900 text-right">
                  {{ formatNumber(stat.TOTALPOINTS, 1) }}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- Game Log -->
      <div v-if="player.gameLog && player.gameLog.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200 flex justify-between items-center">
          <h2 class="text-xl font-semibold text-gray-900">Game Log</h2>
          <button @click="showAllGames = !showAllGames" 
                  class="text-sm text-blue-600 hover:text-blue-800">
            {{ showAllGames ? 'Show Recent' : 'Show All' }}
          </button>
        </div>
        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Week</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Opponent</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Score</th>
                <th v-if="player.showBlocking" class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Blocking</th>
                <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Total</th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-for="(game, index) in displayedGames" :key="`${game.SEASON}-${game.WEEK}`" 
                  :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                  {{ formatDate(game.GAMEDATE) }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                  Week {{ game.WEEK }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                  {{ game.OPPONENT }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right">
                  {{ formatNumber(game.PLAYERSCORE, 1) }}
                </td>
                <td v-if="player.showBlocking" class="px-4 py-3 whitespace-nowrap text-sm text-gray-500 text-right">
                  {{ formatNumber(game.BLOCKINGPOINTS, 1) }}
                </td>
                <td class="px-4 py-3 whitespace-nowrap text-sm font-medium text-gray-900 text-right">
                  {{ formatNumber(game.TOTALPOINTS, 1) }}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- Next Opponent Analysis -->
      <div v-if="player.nextOpponent" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-xl font-semibold text-gray-900">Next Opponent: {{ player.nextOpponent }}</h2>
        </div>
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 p-6">
          <!-- Player vs Opponent -->
          <div v-if="player.playerVsOpponent && player.playerVsOpponent.length > 0">
            <h3 class="text-lg font-medium text-gray-900 mb-3">{{ player.name }} vs {{ player.nextOpponent }}</h3>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase">Date</th>
                    <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase">Score</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(game, index) in player.playerVsOpponent" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900">
                      {{ formatDate(game.GAMEDATE) }}
                    </td>
                    <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900 text-right">
                      {{ formatNumber(game.TOTALPOINTS, 1) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Position vs Opponent -->
          <div v-if="player.positionVsOpponent && player.positionVsOpponent.length > 0">
            <h3 class="text-lg font-medium text-gray-900 mb-3">{{ player.position }}s vs {{ player.nextOpponent }}</h3>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase">Avg</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in player.positionVsOpponent.slice(0, 10)" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900">
                      {{ player.PLAYER }}
                    </td>
                    <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900 text-right">
                      {{ formatNumber(player.AVERAGE, 1) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>

    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'

// Route and reactive data
const route = useRoute()
const playerId = computed(() => route.params.id)

const player = ref(null)
const stats = ref([])
const loading = ref(true)
const error = ref('')
const showAllGames = ref(false)

// Fetch player details
const fetchPlayerDetails = async () => {
  if (!playerId.value) {
    error.value = 'No player ID provided'
    loading.value = false
    return
  }
  
  loading.value = true
  error.value = ''
  
  try {
    console.log('Fetching player details for ID:', playerId.value)
    
    // Fetch player details and stats in parallel
    const [playerResponse, statsResponse] = await Promise.all([
      $fetch(`/api/players/detail/${playerId.value}`),
      $fetch(`/api/players/${playerId.value}/stats`).catch((err) => {
        console.warn('Stats API failed:', err.message)
        return { success: false, data: [] }
      })
    ])
    
    if (playerResponse.success) {
      player.value = playerResponse.data
      console.log('Player details loaded:', player.value.name)
    } else {
      error.value = 'Player not found'
    }
    
    if (statsResponse.success) {
      stats.value = statsResponse.data
      console.log(`Loaded ${stats.value.length} weekly stats`)
    }
    
  } catch (err) {
    console.error('Error fetching player details:', err)
    if (err.statusCode === 404) {
      error.value = 'Player not found'
    } else {
      error.value = 'Error loading player details'
    }
  } finally {
    loading.value = false
  }
}

// Computed properties
const displayedGames = computed(() => {
  if (!player.value?.gameLog) return []
  return showAllGames.value ? player.value.gameLog : player.value.gameLog.slice(0, 10)
})

// Utility functions
const getStatusBadgeClass = (status) => {
  const statusColors = {
    'Active': 'bg-green-100 text-green-800',
    'Injured': 'bg-red-100 text-red-800',
    'Questionable': 'bg-yellow-100 text-yellow-800',
    'Doubtful': 'bg-orange-100 text-orange-800',
    'Out': 'bg-red-100 text-red-800'
  }
  return statusColors[status] || 'bg-gray-100 text-gray-800'
}

const formatDate = (dateString) => {
  if (!dateString) return ''
  try {
    return new Date(dateString).toLocaleDateString()
  } catch {
    return dateString
  }
}

const formatNumber = (value, decimals = 0) => {
  if (value === null || value === undefined || value === '') return '0'
  const num = parseFloat(value)
  if (isNaN(num)) return '0'
  return num.toFixed(decimals)
}

const getTeamIdFromPlayer = (player) => {
  // This would need to be implemented based on how team IDs are structured
  // For now, returning a placeholder
  return player.fantasyTeam
}

// Load player details when component mounts
onMounted(() => {
  fetchPlayerDetails()
})

// Watch for route changes (if navigating between players)
watch(() => route.params.id, (newId) => {
  if (newId) {
    fetchPlayerDetails()
  }
})

// Page meta
definePageMeta({
  title: 'Player Details'
})
</script>