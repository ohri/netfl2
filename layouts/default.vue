<template>
  <div class="min-h-screen bg-gray-50">
    <header class="bg-white shadow-sm border-b">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <NuxtLink to="/" class="text-2xl font-bold netfl-primary">
              NetFL
            </NuxtLink>
          </div>
          <nav class="hidden md:flex space-x-8">
            <NuxtLink to="/" class="text-gray-700 hover:text-blue-600">Home</NuxtLink>
            <NuxtLink to="/draft" class="text-gray-700 hover:text-blue-600">Draft</NuxtLink>
            <NuxtLink to="/search" class="text-gray-700 hover:text-blue-600">Search</NuxtLink>
            
            <!-- Teams Dropdown -->
            <div class="relative" ref="teamsDropdown">
              <button 
                @click="toggleTeamsDropdown"
                class="text-gray-700 hover:text-blue-600 flex items-center space-x-1"
                :class="{ 'text-blue-600': teamsDropdownOpen }"
              >
                <span>Teams</span>
                <svg class="w-4 h-4 transition-transform duration-200" :class="{ 'rotate-180': teamsDropdownOpen }" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </button>
              
              <!-- Dropdown Menu -->
              <div 
                v-show="teamsDropdownOpen"
                class="absolute top-full left-0 mt-2 w-56 bg-white rounded-lg shadow-lg border border-gray-200 py-2 z-50"
              >
                <div v-if="teamsLoading" class="px-4 py-2 text-gray-500 text-sm">
                  Loading teams...
                </div>
                <div v-else-if="teamsError" class="px-4 py-2 text-red-500 text-sm">
                  Error loading teams
                </div>
                <template v-else>
                  <NuxtLink 
                    to="/roster" 
                    class="block px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                    @click="closeTeamsDropdown"
                  >
                    All Rosters
                  </NuxtLink>
                  <div class="border-t border-gray-200 my-1"></div>
                  <NuxtLink 
                    v-for="team in teams" 
                    :key="team.id"
                    :to="`/roster?team=${team.id}`"
                    class="block px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                    @click="closeTeamsDropdown"
                  >
                    {{ team.name }}
                  </NuxtLink>
                </template>
              </div>
            </div>
            
            <NuxtLink to="/schedule" class="text-gray-700 hover:text-blue-600">Schedule</NuxtLink>
            <NuxtLink to="/standings" class="text-gray-700 hover:text-blue-600">Standings</NuxtLink>
            <NuxtLink to="/nfl-roster" class="text-gray-700 hover:text-blue-600">NFL Rosters</NuxtLink>
          </nav>
          <div class="flex items-center space-x-4">
            <button class="text-gray-700 hover:text-blue-600">
              Settings
            </button>
          </div>
        </div>
      </div>
    </header>

    <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <slot />
    </main>

    <footer class="bg-gray-800 text-white mt-auto">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="text-center">
          <p>&copy; 2025 NetFL - Netional Football League</p>
        </div>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

// Teams dropdown state
const teamsDropdownOpen = ref(false)
const teamsDropdown = ref(null)
const teams = ref([])
const teamsLoading = ref(false)
const teamsError = ref(false)

// Toggle teams dropdown
const toggleTeamsDropdown = () => {
  teamsDropdownOpen.value = !teamsDropdownOpen.value
  
  // Load teams when dropdown opens for the first time
  if (teamsDropdownOpen.value && teams.value.length === 0) {
    loadTeams()
  }
}

// Close teams dropdown
const closeTeamsDropdown = () => {
  teamsDropdownOpen.value = false
}

// Load teams from API
const loadTeams = async () => {
  teamsLoading.value = true
  teamsError.value = false
  
  try {
    const response = await $fetch('/api/teams')
    if (response.success) {
      teams.value = response.data
    } else {
      teamsError.value = true
    }
  } catch (error) {
    console.error('Error loading teams in navigation:', error)
    teamsError.value = true
  } finally {
    teamsLoading.value = false
  }
}

// Close dropdown when clicking outside
const handleClickOutside = (event) => {
  if (teamsDropdown.value && !teamsDropdown.value.contains(event.target)) {
    closeTeamsDropdown()
  }
}

// Setup event listeners
onMounted(() => {
  document.addEventListener('click', handleClickOutside)
})

onUnmounted(() => {
  document.removeEventListener('click', handleClickOutside)
})
</script>