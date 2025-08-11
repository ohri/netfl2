<template>
  <div>
    <div class="mb-6">
      <h1 class="text-3xl font-bold text-gray-900 mb-4">Team Roster</h1>
      
      <!-- Team Selection Dropdown -->
      <div class="mb-6">
        <label for="team-select" class="block text-sm font-medium text-gray-700 mb-2">
          Select Team:
        </label>
        <div class="flex items-center space-x-4">
          <select 
            id="team-select"
            v-model="selectedTeam"
            @change="loadRoster"
            :disabled="loading"
            class="block w-full max-w-xs px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 disabled:opacity-50"
          >
            <option value="">{{ loading ? '-- Loading Teams --' : '-- Select a Team --' }}</option>
            <option v-for="team in teams" :key="team.id" :value="team.id">
              {{ team.name }}
            </option>
          </select>
          <div v-if="loading" class="text-sm text-gray-500">Loading...</div>
        </div>
        <div v-if="error" class="mt-2 text-sm text-red-600">{{ error }}</div>
      </div>

    </div>


    <!-- Roster Display -->
    <div v-if="selectedTeam && roster.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
      <div class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Name</th>
              <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Pos</th>
              <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">NFL Team</th>
              <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Bye</th>
              <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">NetPPG</th>
              <th class="px-3 py-2 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">St. Dev</th>
              <th v-if="isAdmin" class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <!-- Starting Lineup -->
            <tr v-if="startingLineup.length > 0" class="bg-green-50">
              <td colspan="7" class="px-3 py-1 text-sm font-semibold text-green-700">Starting Lineup</td>
            </tr>
            <tr v-for="player in startingLineup" :key="player.id" class="hover:bg-gray-50">
              <td class="px-3 py-1 whitespace-nowrap text-sm font-medium">
                <NuxtLink :to="`/players/${player.id}`" class="text-blue-600 hover:text-blue-900">
                  {{ player.name }}
                </NuxtLink>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">
                <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-green-100 text-green-800">
                  {{ player.position }}
                </span>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">{{ player.team }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.byeWeek }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.netppg }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.stdev }}</td>
              <td v-if="isAdmin" class="px-3 py-1 whitespace-nowrap text-sm text-blue-600">
                <a href="#" class="hover:text-blue-900">Edit</a>
              </td>
            </tr>
            
            <!-- Bench -->
            <tr v-if="bench.length > 0" class="bg-blue-50">
              <td colspan="7" class="px-3 py-1 text-sm font-semibold text-blue-700">Bench</td>
            </tr>
            <tr v-for="player in bench" :key="player.id" class="hover:bg-gray-50">
              <td class="px-3 py-1 whitespace-nowrap text-sm font-medium">
                <NuxtLink :to="`/players/${player.id}`" class="text-blue-600 hover:text-blue-900">
                  {{ player.name }}
                </NuxtLink>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">
                <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-blue-100 text-blue-800">
                  {{ player.position }}
                </span>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">{{ player.team }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.byeWeek }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.netppg }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.stdev }}</td>
              <td v-if="isAdmin" class="px-3 py-1 whitespace-nowrap text-sm text-blue-600">
                <a href="#" class="hover:text-blue-900">Edit</a>
              </td>
            </tr>
            
            <!-- Injured Reserve -->
            <tr v-if="injuredReserve.length > 0" class="bg-red-50">
              <td colspan="7" class="px-3 py-1 text-sm font-semibold text-red-700">Injured Reserve</td>
            </tr>
            <tr v-for="player in injuredReserve" :key="player.id" class="hover:bg-gray-50">
              <td class="px-3 py-1 whitespace-nowrap text-sm font-medium">
                <NuxtLink :to="`/players/${player.id}`" class="text-blue-600 hover:text-blue-900">
                  {{ player.name }}
                </NuxtLink>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">
                <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-red-100 text-red-800">
                  {{ player.position }}
                </span>
              </td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500">{{ player.team }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.byeWeek }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.netppg }}</td>
              <td class="px-3 py-1 whitespace-nowrap text-sm text-gray-500 text-right">{{ player.stdev }}</td>
              <td v-if="isAdmin" class="px-3 py-1 whitespace-nowrap text-sm text-blue-600">
                <a href="#" class="hover:text-blue-900">Edit</a>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- No Team Selected -->
    <div v-else-if="!selectedTeam" class="text-center py-12">
      <p class="text-gray-500 text-lg">Please select a team to view their roster.</p>
    </div>

    <!-- No Players Found -->
    <div v-else class="text-center py-12">
      <p class="text-gray-500 text-lg">No players found for this team.</p>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'

// Reactive data
const selectedTeam = ref('')
const roster = ref([])
const teams = ref([])
const loading = ref(false)
const error = ref('')


// Fetch teams from database
const fetchTeams = async () => {
  loading.value = true
  error.value = ''
  
  try {
    const response = await $fetch('/api/teams')
    
    if (response.success) {
      teams.value = response.data
    } else {
      error.value = 'Failed to load teams'
    }
  } catch (err) {
    console.error('Error fetching teams:', err)
    error.value = 'Error connecting to database'
    
    // Fallback to mock data if database fails
    teams.value = [
      { id: 1, name: 'Team Alpha' },
      { id: 2, name: 'Team Beta' },
      { id: 3, name: 'Team Gamma' },
      { id: 4, name: 'Team Delta' },
      { id: 5, name: 'Team Epsilon' },
      { id: 6, name: 'Team Zeta' },
      { id: 7, name: 'Team Eta' },
      { id: 8, name: 'Team Theta' },
      { id: 9, name: 'Team Iota' },
      { id: 10, name: 'Team Kappa' },
      { id: 11, name: 'Team Lambda' },
      { id: 12, name: 'Team Mu' },
      { id: 13, name: 'Team Nu' },
      { id: 14, name: 'Team Xi' },
      { id: 15, name: 'Team Omicron' },
      { id: 16, name: 'Team Pi' }
    ]
  } finally {
    loading.value = false
  }
}

// Get route for watching changes
const route = useRoute()

// Load teams when component mounts
onMounted(() => {
  fetchTeams()
  
  // Check if there's a team parameter in the URL
  if (route.query.team) {
    selectedTeam.value = route.query.team
    loadRoster()
  }
})

// Watch for route changes to handle navigation dropdown selections
watch(() => route.query.team, (newTeamId) => {
  if (newTeamId && newTeamId !== selectedTeam.value) {
    selectedTeam.value = newTeamId
    loadRoster()
  }
}, { immediate: false })


// Reactive data for admin status
const isAdmin = ref(true) // TODO: Replace with actual user role check

// Generate more realistic stubbed player data (60+ players)
const generateStubbedPlayers = () => {
  const positions = ['QB', 'RB', 'WR', 'TE', 'K', 'DST']
  const nflTeams = ['BUF', 'SF', 'KC', 'PHI', 'DAL', 'MIA', 'BAL', 'DET', 'CLE', 'LAR', 'NYG', 'NYJ', 'NE', 'WAS', 'TB', 'NO', 'ATL', 'CAR', 'MIN', 'GB', 'CHI', 'DEN', 'LV', 'LAC', 'PIT', 'CIN', 'HOU', 'IND', 'TEN', 'JAX', 'SEA', 'ARI']
  const firstNames = ['Josh', 'Christian', 'Davante', 'Travis', 'Justin', 'Saquon', 'Tyreek', 'CeeDee', 'Lamar', 'Derrick', 'Stefon', 'Mark', 'Amon-Ra', 'Nick', 'Cooper', 'Aaron', 'Tom', 'Patrick', 'Jonathan', 'Alvin', 'DeAndre', 'Julio', 'Mike', 'Ezekiel', 'Leonard', 'George', 'T.J.', 'Myles', 'Aaron', 'Jalen']
  const lastNames = ['Allen', 'McCaffrey', 'Adams', 'Kelce', 'Tucker', 'Barkley', 'Hill', 'Lamb', 'Jackson', 'Henry', 'Diggs', 'Andrews', 'St. Brown', 'Chubb', 'Kupp', 'Rodgers', 'Brady', 'Mahomes', 'Taylor', 'Kamara', 'Hopkins', 'Jones', 'Evans', 'Elliott', 'Fournette', 'Kittle', 'Watt', 'Garrett', 'Donald', 'Hurts']
  const statuses = ['Active', 'Active', 'Active', 'Active', 'Active', 'Injured', 'Questionable']
  const rosterStatuses = ['starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'ir', 'ir', 'ir']
  
  const players = []
  for (let i = 1; i <= 62; i++) {
    const firstName = firstNames[Math.floor(Math.random() * firstNames.length)]
    const lastName = lastNames[Math.floor(Math.random() * lastNames.length)]
    const position = positions[Math.floor(Math.random() * positions.length)]
    const team = nflTeams[Math.floor(Math.random() * nflTeams.length)]
    const status = statuses[Math.floor(Math.random() * statuses.length)]
    const rosterStatus = rosterStatuses[i - 1] || 'bench'
    const netppg = (Math.random() * 25 + 2).toFixed(1)
    const stdev = (Math.random() * 8 + 1).toFixed(1)
    const byeWeek = Math.floor(Math.random() * 18) + 1 // Week 1-18
    
    players.push({
      id: i,
      name: `${firstName} ${lastName}`,
      position,
      team,
      status,
      rosterStatus,
      netppg,
      stdev,
      byeWeek
    })
  }
  return players
}

const stubbedPlayers = generateStubbedPlayers()

// Computed properties to filter players by roster status
const startingLineup = computed(() => roster.value.filter(player => player.rosterStatus === 'starting'))
const bench = computed(() => roster.value.filter(player => player.rosterStatus === 'bench'))
const injuredReserve = computed(() => roster.value.filter(player => player.rosterStatus === 'ir'))

// Function to load roster data from database
const loadRoster = async () => {
  if (!selectedTeam.value) {
    roster.value = []
    return
  }
  
  loading.value = true
  error.value = ''
  
  try {
    console.log('Loading roster for team:', selectedTeam.value)
    const response = await $fetch(`/api/players/${selectedTeam.value}`)
    
    if (response.success) {
      roster.value = response.data
      console.log(`Loaded ${response.data.length} players for team ${selectedTeam.value}`)
    } else {
      error.value = 'Failed to load roster'
      roster.value = []
    }
  } catch (err) {
    console.error('Error fetching roster:', err)
    error.value = 'Error loading roster from database'
    
    // Fallback to stubbed data if database fails
    console.log('Falling back to stubbed data')
    roster.value = stubbedPlayers
  } finally {
    loading.value = false
  }
}

// Page meta
definePageMeta({
  title: 'Team Roster'
})
</script>