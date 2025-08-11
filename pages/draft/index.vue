<template>
  <div>
    <!-- Loading State -->
    <div v-if="loading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Loading draft data...</p>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="text-center py-16">
      <div class="text-red-500 mb-4">
        <svg class="mx-auto h-16 w-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.694-.833-2.464 0L4.35 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
        </svg>
      </div>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Error Loading Draft</h3>
      <p class="text-gray-500 mb-4">{{ error }}</p>
      <button @click="loadDraftData()" class="text-blue-600 hover:text-blue-800">
        Try Again
      </button>
    </div>

    <!-- Draft Content -->
    <div v-else>
    <!-- Draft Header -->
    <div class="mb-6">
      <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between">
        <div>
          <h1 class="text-3xl font-bold text-gray-900 mb-2">Draft Board</h1>
          <p class="text-gray-600">{{ selectedYear }} Season Draft</p>
        </div>
        <div class="mt-4 lg:mt-0 flex flex-col sm:flex-row sm:space-x-4 space-y-4 sm:space-y-0">
          <div class="bg-white rounded-lg shadow p-4">
            <label for="year-select" class="block text-sm font-medium text-gray-700 mb-2">
              Draft Year:
            </label>
            <select 
              id="year-select"
              v-model="selectedYear"
              @change="onYearChange"
              class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
            >
              <option v-for="year in availableYears" :key="year" :value="year">
                {{ year }}
              </option>
            </select>
          </div>
          <div class="bg-white rounded-lg shadow p-4">
            <label for="team-select" class="block text-sm font-medium text-gray-700 mb-2">
              Filter by Team:
            </label>
            <select 
              id="team-select"
              v-model="selectedTeam"
              class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
            >
              <option value="">All Teams</option>
              <option v-for="team in availableTeams" :key="team.id" :value="team.id">
                {{ team.name }}
              </option>
            </select>
          </div>
          <div class="bg-white rounded-lg shadow p-4">
            <label for="round-select" class="block text-sm font-medium text-gray-700 mb-2">
              Select Round:
            </label>
            <select 
              id="round-select"
              v-model="selectedRound"
              class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
            >
              <option v-for="round in totalRounds" :key="round" :value="round">
                Round {{ round }}
              </option>
            </select>
          </div>
        </div>
      </div>
    </div>

    <!-- Current Pick Info -->
    <div class="bg-blue-50 border border-blue-200 rounded-lg p-4 mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-lg font-semibold text-blue-900">
            Pick {{ draftStatus.currentPick }} - {{ draftStatus.currentTeam }}
          </h2>
          <p class="text-blue-700">{{ draftStatus.currentTeamAbbrev || draftStatus.currentTeam }} is on the clock</p>
        </div>
        <div class="text-right">
          <div class="text-sm text-blue-600">Round {{ draftStatus.currentRound }}</div>
          <div class="text-sm text-blue-600">Pick {{ draftStatus.currentPickInRound }} of 16</div>
        </div>
      </div>
    </div>

    <!-- Draft Board -->
    <div class="bg-white rounded-lg shadow">
      <div class="px-6 py-4 border-b border-gray-200">
        <h3 class="text-lg font-semibold text-gray-900">Draft Board - Round {{ selectedRound }}</h3>
      </div>
          <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
              <thead class="bg-gray-50">
                <tr>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Pick</th>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Original Owner</th>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Current Owner</th>
                  <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Player</th>
                  <th class="px-3 py-2 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Rating</th>
                  <th class="px-3 py-2 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Due Time</th>
                </tr>
              </thead>
              <tbody class="bg-white divide-y divide-gray-200">
                <tr v-for="pick in roundPicks" :key="pick.pickNumber" 
                    :class="pick.pickNumber === draftStatus.currentPick ? 'bg-blue-50' : pick.selected ? 'bg-gray-50' : ''"
                    class="hover:bg-gray-50">
                  <td class="px-3 py-2 whitespace-nowrap text-sm font-medium text-gray-900">
                    {{ pick.pickNumber }}
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900">
                    <div class="text-sm font-medium">{{ pick.originalOwner.teamName }}</div>
                    <div class="text-xs text-gray-500">{{ pick.originalOwner.ownerName }}</div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-sm text-gray-900">
                    <div class="text-sm font-medium" :class="pick.traded ? 'text-orange-600' : 'text-gray-900'">
                      {{ pick.currentOwner.teamName }}
                    </div>
                    <div class="text-xs text-gray-500">{{ pick.currentOwner.ownerName }}</div>
                    <div v-if="pick.traded" class="text-xs text-orange-600 font-medium">TRADED</div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-sm">
                    <div v-if="pick.selected">
                      <NuxtLink :to="`/players/${pick.playerId}`" 
                                class="font-medium text-blue-600 hover:text-blue-800 hover:underline">
                        {{ pick.playerName }}
                      </NuxtLink>
                      <div class="text-xs text-gray-500 mt-1">{{ pick.description }}</div>
                    </div>
                    <button v-else @click="console.log('Button clicked!'); navigateToSelection(pick.pickNumber)" 
                            class="text-blue-600 hover:text-blue-800 hover:underline font-medium cursor-pointer bg-transparent border-none p-0">
                      {{ pick.pickNumber <= draftStatus.currentPick ? 'Make Selection' : 'Select Player' }}
                    </button>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-sm text-center">
                    <div v-if="pick.selected">
                      <div v-if="pick.rating" class="text-sm font-medium text-yellow-600 mb-1">
                        {{ pick.rating }}/5
                      </div>
                      <div v-if="canRatePick(pick)" class="flex justify-center space-x-1">
                        <button 
                          v-for="star in 5" 
                          :key="star"
                          @click="ratePick(pick.pickId, star)"
                          :class="star <= (pendingRatings[pick.pickId] || 0) ? 'text-yellow-500' : 'text-gray-300'"
                          class="hover:text-yellow-400 text-lg leading-none"
                          :disabled="submittingRating === pick.pickId"
                        >
                          ★
                        </button>
                      </div>
                      <div v-else-if="!pick.rating" class="text-xs text-gray-400">
                        No rating
                      </div>
                    </div>
                    <div v-else class="text-xs text-gray-400">-</div>
                  </td>
                  <td class="px-3 py-2 whitespace-nowrap text-sm text-center text-gray-500">
                    <div v-if="pick.selected" class="text-xs text-gray-500">{{ pick.pickTime }}</div>
                    <div v-else-if="pick.pickNumber <= draftStatus.currentPick" class="text-sm font-medium text-blue-600">{{ pick.dueTime }}</div>
                    <div v-else class="text-xs text-gray-400">{{ pick.dueTime }}</div>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'

const router = useRouter()

// Draft data
const draftStatus = ref({
  year: new Date().getFullYear(),
  currentRound: 1,
  currentPick: 1,
  currentPickInRound: 1,
  currentTeam: 'Loading...',
  currentTeamAbbrev: 'Loading...'
})

const selectedRound = ref(1)
const selectedYear = ref(new Date().getFullYear())
const selectedTeam = ref('')
const availableYears = ref([])
const availableTeams = ref([])
const totalRounds = ref(20)
const draftPicks = ref([])
const loading = ref(true)
const error = ref('')

// Rating state
const currentUser = ref({ id: 1, teamId: null }) // Mock user - replace with actual auth
const pendingRatings = ref({})
const submittingRating = ref(null)

// Load draft data from API
const loadDraftData = async (year = null) => {
  try {
    loading.value = true
    error.value = ''
    
    const targetYear = year || selectedYear.value
    console.log('Fetching draft data from API for year:', targetYear)
    
    const url = `/api/draft${targetYear ? `?year=${targetYear}` : ''}`
    const response = await $fetch(url)
    
    if (response.success) {
      const data = response.data
      
      // Update draft status
      draftStatus.value = data.draftStatus
      
      // Update picks data
      draftPicks.value = data.picks
      
      // Update round selection
      selectedRound.value = data.draftStatus.currentRound
      totalRounds.value = data.totalRounds
      
      // Extract unique teams from picks data
      const teamsSet = new Set()
      data.picks.forEach(pick => {
        teamsSet.add(JSON.stringify({
          id: pick.currentOwner.teamId,
          name: pick.currentOwner.teamName
        }))
      })
      
      availableTeams.value = Array.from(teamsSet)
        .map(teamStr => JSON.parse(teamStr))
        .sort((a, b) => a.name.localeCompare(b.name))
      
      console.log('Draft data loaded successfully:', {
        year: targetYear,
        totalPicks: data.picks.length,
        currentPick: data.draftStatus.currentPick,
        currentTeam: data.draftStatus.currentTeam,
        teamsCount: availableTeams.value.length
      })
    } else {
      error.value = 'Failed to load draft data'
    }
  } catch (err) {
    console.error('Error loading draft data:', err)
    error.value = 'Error loading draft data'
  } finally {
    loading.value = false
  }
}

// Handle year change
const onYearChange = () => {
  console.log('Year changed to:', selectedYear.value)
  loadDraftData(selectedYear.value)
}

// Generate available years (current year and previous years)
const generateAvailableYears = () => {
  const currentYear = new Date().getFullYear()
  const years = []
  
  // Add current year and previous 10 years
  for (let year = currentYear; year >= currentYear - 10; year--) {
    years.push(year)
  }
  
  availableYears.value = years
}

// Computed property to show filtered picks
const roundPicks = computed(() => {
  let filteredPicks = draftPicks.value
  
  // If a team is selected, show all picks for that team across all rounds
  if (selectedTeam.value) {
    filteredPicks = filteredPicks.filter(pick => 
      pick.currentOwner.teamId === selectedTeam.value
    )
  } else {
    // If no team is selected, show only picks from the selected round
    filteredPicks = filteredPicks.filter(pick => pick.round === selectedRound.value)
  }
  
  return filteredPicks
})



// Navigation function
const navigateToSelection = async (pickNumber) => {
  console.log('Navigating to:', `/draft/select?pick=${pickNumber}`)
  console.log('Current route:', router.currentRoute.value.path)
  try {
    await navigateTo(`/draft/select?pick=${pickNumber}`)
    console.log('Navigation completed')
  } catch (error) {
    console.error('Navigation error:', error)
    // Try alternative method
    try {
      await router.push(`/draft/select?pick=${pickNumber}`)
      console.log('Router push completed')
    } catch (routerError) {
      console.error('Router push error:', routerError)
    }
  }
}

// Helper functions
// Rating functions
const canRatePick = (pick) => {
  // User can rate if the pick is selected and they don't own the pick
  return pick.selected && pick.currentOwner.teamId !== currentUser.value.teamId
}

const ratePick = async (pickId, rating) => {
  if (submittingRating.value === pickId) return
  
  try {
    submittingRating.value = pickId
    pendingRatings.value[pickId] = rating
    
    const response = await $fetch('/api/draft/rate', {
      method: 'POST',
      body: {
        pickId,
        rating,
        userId: currentUser.value.id
      }
    })
    
    if (response.success) {
      // Update the pick's rating in the local data
      const pick = draftPicks.value.find(p => p.pickId === pickId)
      if (pick) {
        pick.rating = rating
      }
      
      // Clear pending rating
      delete pendingRatings.value[pickId]
      
      console.log('Rating submitted successfully')
    } else {
      // Reset pending rating on failure
      delete pendingRatings.value[pickId]
      console.error('Failed to submit rating')
    }
  } catch (error) {
    console.error('Error submitting rating:', error)
    delete pendingRatings.value[pickId]
    
    // Show user-friendly error messages
    if (error.statusCode === 403) {
      alert('You cannot rate your own pick')
    } else if (error.statusCode === 404) {
      alert('Pick not found')
    } else {
      alert('Failed to submit rating. Please try again.')
    }
  } finally {
    submittingRating.value = null
  }
}

const getPositionColor = (position) => {
  const colors = {
    QB: 'bg-red-100 text-red-800',
    RB: 'bg-green-100 text-green-800',
    WR: 'bg-blue-100 text-blue-800',
    TE: 'bg-yellow-100 text-yellow-800',
    K: 'bg-purple-100 text-purple-800',
    DST: 'bg-gray-100 text-gray-800'
  }
  return colors[position] || 'bg-gray-100 text-gray-800'
}


// Initialize data on mount
onMounted(() => {
  generateAvailableYears()
  loadDraftData()
})

// Page meta
definePageMeta({
  title: 'Draft Board'
})
</script>