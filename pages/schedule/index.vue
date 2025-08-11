<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading schedules...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Error Loading Schedules</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <button @click="loadSchedules()" class="text-blue-600 hover:text-blue-800">
        Try Again
      </button>
    </div>

    <!-- Schedule Content -->
    <div v-else-if="scheduleData">
      <!-- Header -->
      <div class="mb-6">
        <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 class="text-3xl font-bold text-gray-900 mb-2">Schedule</h1>
            <p class="text-gray-600">{{ scheduleData.season }} Season</p>
          </div>
          <div class="mt-4 sm:mt-0 flex flex-col sm:flex-row gap-4">
            <!-- Season Selector -->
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

            <!-- View Toggle -->
            <div class="bg-white rounded-lg shadow p-4">
              <label class="block text-sm font-medium text-gray-700 mb-2">View:</label>
              <div class="flex rounded-md shadow-sm" role="group">
                <button
                  @click="currentView = 'week'"
                  :class="[
                    'px-4 py-2 text-sm font-medium border',
                    currentView === 'week' 
                      ? 'bg-blue-600 text-white border-blue-600' 
                      : 'bg-white text-gray-700 border-gray-300 hover:bg-gray-50'
                  ]"
                  class="rounded-l-md"
                >
                  By Week
                </button>
                <button
                  @click="currentView = 'team'"
                  :class="[
                    'px-4 py-2 text-sm font-medium border-t border-b border-r',
                    currentView === 'team' 
                      ? 'bg-blue-600 text-white border-blue-600' 
                      : 'bg-white text-gray-700 border-gray-300 hover:bg-gray-50'
                  ]"
                  class="rounded-r-md"
                >
                  By Team
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- By Week View -->
      <div v-if="currentView === 'week'" class="space-y-6">
        <div v-for="week in scheduleData.byWeek" :key="week.weekNumber" 
             class="bg-white rounded-lg shadow overflow-hidden">
          <div class="px-6 py-3 bg-blue-600">
            <h2 class="text-xl font-semibold text-white">Week {{ week.weekNumber }}</h2>
          </div>
          <div class="p-6">
            <div class="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
              <div v-for="game in week.games" :key="game.gameId" 
                   class="border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow">
                <div class="flex items-center justify-between">
                  <div class="flex-1">
                    <div class="text-sm text-gray-500 mb-1">{{ formatGameTime(game.gameTime) }}</div>
                    <div class="space-y-2">
                      <!-- Visiting Team -->
                      <div class="flex items-center justify-between">
                        <div class="flex items-center">
                          <span class="text-sm font-medium text-gray-900">{{ game.visitingTeam }}</span>
                        </div>
                        <div class="text-lg font-bold" :class="game.isComplete ? 'text-gray-900' : 'text-gray-400'">
                          {{ game.isComplete ? game.visitorScore : '-' }}
                        </div>
                      </div>
                      <!-- At Symbol -->
                      <div class="text-center text-gray-400 text-sm">@</div>
                      <!-- Home Team -->
                      <div class="flex items-center justify-between">
                        <div class="flex items-center">
                          <span class="text-sm font-medium text-gray-900">{{ game.homeTeam }}</span>
                        </div>
                        <div class="text-lg font-bold" :class="game.isComplete ? 'text-gray-900' : 'text-gray-400'">
                          {{ game.isComplete ? game.homeScore : '-' }}
                        </div>
                      </div>
                    </div>
                    <!-- Winner Indicator -->
                    <div v-if="game.isComplete" class="mt-2 text-xs">
                      <span v-if="game.homeScore > game.visitorScore" class="text-green-600 font-medium">
                        {{ game.homeTeam }} wins
                      </span>
                      <span v-else-if="game.visitorScore > game.homeScore" class="text-green-600 font-medium">
                        {{ game.visitingTeam }} wins
                      </span>
                      <span v-else class="text-yellow-600 font-medium">Tie</span>
                    </div>
                  </div>
                  <!-- Box Score Link -->
                  <div v-if="game.isComplete" class="ml-4">
                    <NuxtLink :to="`/schedule/boxscore?gameId=${game.gameId}`"
                              class="text-blue-600 hover:text-blue-800 text-sm font-medium">
                      Box Score
                    </NuxtLink>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- By Team View -->
      <div v-if="currentView === 'team'" class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-3 bg-blue-600">
          <h2 class="text-xl font-semibold text-white">Schedules by Team</h2>
        </div>
        <div class="p-6">
          <div class="grid gap-6 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            <div v-for="team in scheduleData.byTeam" :key="team.teamId" 
                 class="border border-gray-200 rounded-lg p-4">
              <h3 class="text-lg font-semibold text-gray-900 mb-4 text-center border-b pb-2">
                {{ team.teamName }}
              </h3>
              <div class="space-y-1">
                <div v-for="game in team.games" :key="game.gameId" 
                     class="text-sm border-b border-gray-100 pb-1 last:border-b-0">
                  <div class="flex items-center justify-between gap-2">
                    <!-- Week and Opponent -->
                    <div class="flex-1 min-w-0">
                      <div class="flex items-center gap-2">
                        <span class="text-xs text-gray-500 font-medium w-8">W{{ game.week }}</span>
                        <div class="truncate">
                          <span class="text-gray-600 text-xs">{{ game.isHome ? 'vs' : '@' }}</span>
                          <span class="font-medium text-xs ml-1">{{ game.opponent }}</span>
                        </div>
                      </div>
                    </div>
                    <!-- Score and Result -->
                    <div class="text-right flex-shrink-0">
                      <div v-if="game.isComplete" class="flex items-center gap-1">
                        <div class="text-xs font-bold" :class="game.teamWon ? 'text-green-600' : 'text-red-600'">
                          {{ game.teamScore }}-{{ game.opponentScore }}
                        </div>
                        <div class="text-xs font-medium w-4" :class="game.teamWon ? 'text-green-600' : 'text-red-600'">
                          {{ game.teamWon ? 'W' : 'L' }}
                        </div>
                        <NuxtLink :to="`/schedule/boxscore?gameId=${game.gameId}`"
                                  class="text-blue-600 hover:text-blue-800 text-xs underline ml-1">
                          Box
                        </NuxtLink>
                      </div>
                      <div v-else class="text-gray-400 text-xs">TBD</div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

// Set page title
useHead({
  title: 'Schedule - NetFL'
})

// Reactive data
const scheduleData = ref(null)
const loading = ref(true)
const error = ref(null)
const currentView = ref('week')
const selectedSeason = ref(2024)
const availableSeasons = ref([2024, 2023, 2022, 2021])


// Load schedules data
const loadSchedules = async () => {
  loading.value = true
  error.value = null
  
  try {
    console.log('Loading schedule data for season:', selectedSeason.value)
    
    // Call the real API endpoint
    const response = await $fetch(`/api/schedule?season=${selectedSeason.value}`)
    
    if (response.success) {
      scheduleData.value = response.data
      console.log('Schedule data loaded:', response.data)
    } else {
      error.value = 'Failed to load schedule data'
    }
  } catch (err) {
    error.value = 'Failed to load schedules. Please try again.'
    console.error('Error loading schedules:', err)
  } finally {
    loading.value = false
  }
}

// Handle season change
const onSeasonChange = () => {
  loadSchedules()
}

// Format game time
const formatGameTime = (gameTime) => {
  if (!gameTime) return 'TBD'
  const date = new Date(gameTime)
  return date.toLocaleDateString('en-US', { 
    weekday: 'short', 
    month: 'short', 
    day: 'numeric',
    hour: 'numeric',
    minute: '2-digit'
  })
}


// Load data on component mount
onMounted(() => {
  loadSchedules()
})
</script>