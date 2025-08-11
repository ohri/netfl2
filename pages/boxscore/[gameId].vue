<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading boxscore...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Game Not Found</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <NuxtLink to="/schedule" class="text-blue-600 hover:text-blue-800">
        View Schedule
      </NuxtLink>
    </div>

    <!-- Boxscore Content -->
    <div v-else-if="boxscore" class="space-y-6">
      <!-- Header -->
      <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 bg-gradient-to-r from-green-600 to-green-700 text-white">
          <div class="flex items-center justify-between">
            <div>
              <h1 class="text-3xl font-bold">Game {{ boxscore.gameId }} Boxscore</h1>
              <p class="text-green-100">{{ boxscore.game.season }} Season - Week {{ boxscore.game.week }}</p>
              <p v-if="boxscore.game.gameDate" class="text-green-100">{{ formatDate(boxscore.game.gameDate) }}</p>
            </div>
            <div class="text-right">
              <div class="text-2xl font-bold">
                {{ boxscore.awayTeam.name }} @ {{ boxscore.homeTeam.name }}
              </div>
              <div class="text-green-100">
                Final Score: {{ boxscore.awayTeam.score }} - {{ boxscore.homeTeam.score }}
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Score Summary -->
      <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <!-- Away Team -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-4 bg-gray-50 border-b">
            <div class="flex items-center justify-between">
              <h2 class="text-xl font-semibold text-gray-900">
                {{ boxscore.awayTeam.name }}
                <span class="text-sm text-gray-500">({{ boxscore.awayTeam.record.wins }}-{{ boxscore.awayTeam.record.losses }})</span>
              </h2>
              <div class="text-3xl font-bold" :class="boxscore.winner === 'away' ? 'text-green-600' : 'text-gray-900'">
                {{ boxscore.awayTeam.score }}
              </div>
            </div>
          </div>
          <div class="px-6 py-4">
            <dl class="grid grid-cols-3 gap-4 text-center">
              <div>
                <dt class="text-sm font-medium text-gray-500">Offense</dt>
                <dd class="text-2xl font-bold text-blue-600">{{ boxscore.awayTeam.offense }}</dd>
              </div>
              <div>
                <dt class="text-sm font-medium text-gray-500">Defense</dt>
                <dd class="text-2xl font-bold text-red-600">{{ boxscore.awayTeam.defense }}</dd>
              </div>
              <div>
                <dt class="text-sm font-medium text-gray-500">Total</dt>
                <dd class="text-2xl font-bold text-gray-900">{{ boxscore.awayTeam.total }}</dd>
              </div>
            </dl>
          </div>
        </div>

        <!-- Home Team -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-4 bg-gray-50 border-b">
            <div class="flex items-center justify-between">
              <h2 class="text-xl font-semibold text-gray-900">
                {{ boxscore.homeTeam.name }}
                <span class="text-sm text-gray-500">({{ boxscore.homeTeam.record.wins }}-{{ boxscore.homeTeam.record.losses }})</span>
              </h2>
              <div class="text-3xl font-bold" :class="boxscore.winner === 'home' ? 'text-green-600' : 'text-gray-900'">
                {{ boxscore.homeTeam.score }}
              </div>
            </div>
          </div>
          <div class="px-6 py-4">
            <dl class="grid grid-cols-3 gap-4 text-center">
              <div>
                <dt class="text-sm font-medium text-gray-500">Offense</dt>
                <dd class="text-2xl font-bold text-blue-600">{{ boxscore.homeTeam.offense }}</dd>
              </div>
              <div>
                <dt class="text-sm font-medium text-gray-500">Defense</dt>
                <dd class="text-2xl font-bold text-red-600">{{ boxscore.homeTeam.defense }}</dd>
              </div>
              <div>
                <dt class="text-sm font-medium text-gray-500">Total</dt>
                <dd class="text-2xl font-bold text-gray-900">{{ boxscore.homeTeam.total }}</dd>
              </div>
            </dl>
          </div>
        </div>
      </div>

      <!-- Game Recap -->
      <div v-if="boxscore.recap" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-xl font-semibold text-gray-900">Game Recap</h2>
        </div>
        <div class="px-6 py-4">
          <div class="prose max-w-none" v-html="boxscore.recap"></div>
        </div>
      </div>

      <!-- Player Statistics -->
      <div class="grid grid-cols-1 xl:grid-cols-2 gap-6">
        <!-- Away Team Players -->
        <div class="space-y-6">
          <h2 class="text-2xl font-bold text-gray-900">{{ boxscore.awayTeam.name }} Players</h2>
          
          <!-- Away Starters -->
          <div v-if="boxscore.awayTeam.starters.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-blue-50 border-b">
              <h3 class="text-lg font-semibold text-blue-900">Starters</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase">Score</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.awayTeam.starters" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right font-medium">
                      {{ formatScore(player.PLAYERSCORE) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Away Backups -->
          <div v-if="boxscore.awayTeam.backups.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-yellow-50 border-b">
              <h3 class="text-lg font-semibold text-yellow-900">Backups</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase">Score</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.awayTeam.backups" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right font-medium">
                      {{ formatScore(player.PLAYERSCORE) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Away Inactives -->
          <div v-if="boxscore.awayTeam.inactives.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-red-50 border-b">
              <h3 class="text-lg font-semibold text-red-900">Inactives</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Status</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.awayTeam.inactives" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-red-600">
                      Inactive
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- Home Team Players -->
        <div class="space-y-6">
          <h2 class="text-2xl font-bold text-gray-900">{{ boxscore.homeTeam.name }} Players</h2>
          
          <!-- Home Starters -->
          <div v-if="boxscore.homeTeam.starters.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-blue-50 border-b">
              <h3 class="text-lg font-semibold text-blue-900">Starters</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase">Score</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.homeTeam.starters" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right font-medium">
                      {{ formatScore(player.PLAYERSCORE) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Home Backups -->
          <div v-if="boxscore.homeTeam.backups.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-yellow-50 border-b">
              <h3 class="text-lg font-semibold text-yellow-900">Backups</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase">Score</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.homeTeam.backups" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right font-medium">
                      {{ formatScore(player.PLAYERSCORE) }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Home Inactives -->
          <div v-if="boxscore.homeTeam.inactives.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-4 bg-red-50 border-b">
              <h3 class="text-lg font-semibold text-red-900">Inactives</h3>
            </div>
            <div class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Player</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Pos</th>
                    <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Status</th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(player, index) in boxscore.homeTeam.inactives" :key="index" 
                      :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
                    <td class="px-4 py-3 whitespace-nowrap">
                      <NuxtLink v-if="player.PLAYERID" :to="`/players/${player.PLAYERID}`" 
                                class="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                        {{ player.PLAYER }}
                      </NuxtLink>
                      <span v-else class="font-medium text-gray-900">{{ player.PLAYER }}</span>
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">
                      {{ player.POSITION }}
                    </td>
                    <td class="px-4 py-3 whitespace-nowrap text-sm text-red-600">
                      Inactive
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
const gameId = computed(() => route.params.gameId)

const boxscore = ref(null)
const loading = ref(true)
const error = ref('')

// Fetch boxscore data
const fetchBoxscore = async () => {
  if (!gameId.value) {
    error.value = 'No game ID provided'
    loading.value = false
    return
  }
  
  loading.value = true
  error.value = ''
  
  try {
    console.log('Fetching boxscore for game ID:', gameId.value)
    
    const response = await $fetch(`/api/boxscore/${gameId.value}`)
    
    if (response.success) {
      boxscore.value = response.data
      console.log('Boxscore loaded successfully:', {
        gameId: response.data.gameId,
        homeTeam: response.data.homeTeam.name,
        awayTeam: response.data.awayTeam.name,
        score: `${response.data.awayTeam.score}-${response.data.homeTeam.score}`
      })
    } else {
      error.value = 'Game not found'
    }
    
  } catch (err) {
    console.error('Error fetching boxscore:', err)
    if (err.statusCode === 404) {
      error.value = 'Game not found'
    } else {
      error.value = 'Error loading boxscore'
    }
  } finally {
    loading.value = false
  }
}

// Utility functions
const formatDate = (dateString) => {
  if (!dateString) return ''
  try {
    return new Date(dateString).toLocaleDateString('en-US', {
      weekday: 'long',
      year: 'numeric',
      month: 'long',
      day: 'numeric'
    })
  } catch {
    return dateString
  }
}

const formatScore = (score) => {
  if (score === null || score === undefined) return '0'
  const num = parseFloat(score)
  if (isNaN(num)) return '0'
  return num.toFixed(1)
}

// Load boxscore when component mounts
onMounted(() => {
  fetchBoxscore()
})

// Watch for route changes (if navigating between games)
watch(() => route.params.gameId, (newGameId) => {
  if (newGameId) {
    fetchBoxscore()
  }
})

// Page meta
definePageMeta({
  title: 'Boxscore'
})
</script>