<template>
  <div>
    <div class="mb-6">
      <h1 class="text-3xl font-bold text-gray-900 mb-4">Player Search</h1>
      <p class="text-gray-600 mb-6">Search for players by name, position, fantasy team, or NFL team</p>
      
      <!-- Player Search -->
      <div class="mb-6">
        <div class="flex items-center space-x-4">
          <div class="relative flex-1 max-w-lg">
            <input
              id="player-search"
              v-model="searchTerm"
              @input="handleSearchInput"
              @keyup.enter="searchPlayers"
              :disabled="searchLoading"
              type="text"
              placeholder="Search by name, position, or team... (e.g., 'Josh Allen', 'QB', 'KC')"
              class="block w-full px-4 py-3 text-lg border border-gray-300 rounded-lg shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 disabled:opacity-50"
            >
            <div v-if="searchLoading" class="absolute right-4 top-3.5">
              <div class="animate-spin h-5 w-5 border-2 border-blue-500 border-t-transparent rounded-full"></div>
            </div>
          </div>
          <button
            @click="searchPlayers"
            :disabled="searchLoading || !searchTerm.trim()"
            class="px-6 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed font-medium"
          >
            Search
          </button>
          <button
            v-if="searchResults.length > 0 || searchTerm"
            @click="clearSearch"
            class="px-6 py-3 bg-gray-600 text-white rounded-lg hover:bg-gray-700 font-medium"
          >
            Clear
          </button>
        </div>
        <div v-if="searchError" class="mt-3 text-sm text-red-600">{{ searchError }}</div>
        <div v-if="searchResults.length > 0" class="mt-3 text-sm text-gray-600">
          Found {{ searchResults.length }} players for "{{ lastSearchTerm }}"
        </div>
        <div v-else-if="lastSearchTerm && !searchLoading" class="mt-3 text-sm text-gray-500">
          No players found for "{{ lastSearchTerm }}"
        </div>
      </div>
    </div>

    <!-- Search Results Display -->
    <div v-if="searchResults.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
      <div class="px-6 py-4 bg-blue-50 border-b">
        <h2 class="text-xl font-semibold text-blue-900">Search Results</h2>
      </div>
      <div class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Name</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Position</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Fantasy Team</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">NFL Team</th>
              <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Bye Week</th>
              <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">NetPPG</th>
              <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">St. Dev</th>
              <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Games</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="player in searchResults" :key="player.id" class="hover:bg-gray-50">
              <td class="px-4 py-3 whitespace-nowrap">
                <NuxtLink :to="`/players/${player.id}`" class="text-sm font-medium text-blue-600 hover:text-blue-900">
                  {{ player.name }}
                </NuxtLink>
              </td>
              <td class="px-4 py-3 whitespace-nowrap">
                <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium" 
                      :class="getPositionBadgeClass(player.position)">
                  {{ player.position }}
                </span>
              </td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                <div class="font-medium">{{ player.fantasyTeam }}</div>
              </td>
              <td class="px-4 py-3 whitespace-nowrap">
                <span class="inline-flex items-center px-2 py-1 rounded text-xs font-medium bg-gray-100 text-gray-800">
                  {{ player.nflTeam }}
                </span>
              </td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.byeWeek || '-' }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900 text-right font-medium">{{ player.netppg }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.stdev }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.games }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- No Search Yet -->
    <div v-else-if="!lastSearchTerm" class="text-center py-16">
      <svg class="mx-auto h-16 w-16 text-gray-400 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
      </svg>
      <h3 class="text-lg font-medium text-gray-900 mb-2">Search for Players</h3>
      <p class="text-gray-500 max-w-md mx-auto">
        Enter a player name, position, fantasy team, or NFL team to find players across the league. 
        Examples: "Josh Allen", "QB", "Kansas City", "KC"
      </p>
    </div>

    <!-- Loading State -->
    <div v-else-if="searchLoading" class="text-center py-16">
      <div class="animate-spin mx-auto h-8 w-8 border-4 border-blue-500 border-t-transparent rounded-full mb-4"></div>
      <p class="text-gray-500">Searching players...</p>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

// Search related data
const searchTerm = ref('')
const searchResults = ref([])
const searchLoading = ref(false)
const searchError = ref('')
const lastSearchTerm = ref('')
const searchTimeout = ref(null)

// Search players function
const searchPlayers = async () => {
  if (!searchTerm.value.trim()) {
    searchError.value = 'Please enter a search term'
    return
  }
  
  searchLoading.value = true
  searchError.value = ''
  
  try {
    console.log('Searching for players:', searchTerm.value)
    const response = await $fetch(`/api/players/search?q=${encodeURIComponent(searchTerm.value)}`)
    
    if (response.success) {
      searchResults.value = response.data
      lastSearchTerm.value = searchTerm.value
      console.log(`Found ${response.data.length} players for search: ${searchTerm.value}`)
    } else {
      searchError.value = 'Failed to search players'
      searchResults.value = []
    }
  } catch (err) {
    console.error('Error searching players:', err)
    searchError.value = 'Error searching players'
    searchResults.value = []
  } finally {
    searchLoading.value = false
  }
}

// Handle search input with debouncing
const handleSearchInput = () => {
  // Clear previous timeout
  if (searchTimeout.value) {
    clearTimeout(searchTimeout.value)
  }
  
  // Clear search results if input is empty
  if (!searchTerm.value.trim()) {
    searchResults.value = []
    lastSearchTerm.value = ''
    return
  }
  
  // Set timeout for auto-search after 500ms of no typing
  searchTimeout.value = setTimeout(() => {
    if (searchTerm.value.trim().length >= 2) {
      searchPlayers()
    }
  }, 500)
}

// Clear search function
const clearSearch = () => {
  searchTerm.value = ''
  searchResults.value = []
  searchError.value = ''
  lastSearchTerm.value = ''
  
  if (searchTimeout.value) {
    clearTimeout(searchTimeout.value)
  }
}

// Get position badge styling
const getPositionBadgeClass = (position) => {
  const positionColors = {
    'QB': 'bg-purple-100 text-purple-800',
    'RB': 'bg-green-100 text-green-800', 
    'WR': 'bg-blue-100 text-blue-800',
    'TE': 'bg-orange-100 text-orange-800',
    'K': 'bg-yellow-100 text-yellow-800',
    'DST': 'bg-red-100 text-red-800',
    'OL': 'bg-gray-100 text-gray-800'
  }
  return positionColors[position] || 'bg-gray-100 text-gray-800'
}

// Check for search term in URL query on page load
onMounted(() => {
  const route = useRoute()
  if (route.query.q) {
    searchTerm.value = route.query.q
    searchPlayers()
  }
})

// Page meta
definePageMeta({
  title: 'Player Search'
})
</script>