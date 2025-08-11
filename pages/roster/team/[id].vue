<template>
  <div>
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-3xl font-bold text-gray-900 mb-2">{{ teamName || 'Team Roster' }}</h1>
          <div class="text-gray-600" v-if="selectedTeamInfo">
            {{ selectedTeamInfo.city }} • {{ selectedTeamInfo.stadium }}
          </div>
        </div>
        <div class="flex items-center space-x-4">
          <NuxtLink to="/roster" class="bg-gray-600 text-white px-4 py-2 rounded-lg hover:bg-gray-700 font-medium">
            All Teams
          </NuxtLink>
        </div>
      </div>
    </div>

    <!-- Team Selection Info -->
    <div v-if="loading" class="text-center py-12">
      <p class="text-gray-500 text-lg">Loading roster...</p>
    </div>

    <!-- Roster Display -->
    <div v-else-if="selectedTeam && roster.length > 0" class="bg-white rounded-lg shadow overflow-hidden">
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

    <!-- No Players Found -->
    <div v-else class="text-center py-12">
      <p class="text-gray-500 text-lg">No players found for this team.</p>
      <NuxtLink to="/roster" class="text-blue-600 hover:text-blue-800 mt-2 inline-block">
        View all teams
      </NuxtLink>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'

// Get team ID from route parameter
const route = useRoute()
const teamId = computed(() => route.params.id)

// Reactive data
const selectedTeam = ref('')
const roster = ref([])
const teams = ref([])
const loading = ref(true)
const error = ref('')

// Reactive data for admin status
const isAdmin = ref(true) // TODO: Replace with actual user role check

// Get team info
const selectedTeamInfo = computed(() => {
  return teams.value.find(team => team.id == teamId.value)
})

const teamName = computed(() => {
  return selectedTeamInfo.value?.name || `Team ${teamId.value}`
})

// Generate more realistic stubbed player data (60+ players)
const generateStubbedPlayers = () => {
  const positions = ['QB', 'RB', 'WR', 'TE', 'K', 'DST']
  const nflTeams = ['BUF', 'SF', 'KC', 'PHI', 'DAL', 'MIA', 'BAL', 'DET', 'CLE', 'LAR', 'NYG', 'NYJ', 'NE', 'WAS', 'TB', 'NO', 'ATL', 'CAR', 'MIN', 'GB', 'CHI', 'DEN', 'LV', 'LAC', 'PIT', 'CIN', 'HOU', 'IND', 'TEN', 'JAX', 'SEA', 'ARI']
  const firstNames = ['Josh', 'Christian', 'Davante', 'Travis', 'Justin', 'Saquon', 'Tyreek', 'CeeDee', 'Lamar', 'Derrick', 'Stefon', 'Mark', 'Amon-Ra', 'Nick', 'Cooper', 'Aaron', 'Tom', 'Patrick', 'Jonathan', 'Alvin', 'DeAndre', 'Julio', 'Mike', 'Ezekiel', 'Leonard', 'George', 'T.J.', 'Myles', 'Aaron', 'Jalen']
  const lastNames = ['Allen', 'McCaffrey', 'Adams', 'Kelce', 'Tucker', 'Barkley', 'Hill', 'Lamb', 'Jackson', 'Henry', 'Diggs', 'Andrews', 'St. Brown', 'Chubb', 'Kupp', 'Rodgers', 'Brady', 'Mahomes', 'Taylor', 'Kamara', 'Hopkins', 'Jones', 'Evans', 'Elliott', 'Fournette', 'Kittle', 'Watt', 'Garrett', 'Donald', 'Hurts']
  const statuses = ['Active', 'Active', 'Active', 'Active', 'Active', 'Injured', 'Questionable']
  const rosterStatuses = ['starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'starting', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'bench', 'ir', 'ir', 'ir']
  
  // Use deterministic "random" for consistency between server and client
  const seedRandom = (seed) => {
    const x = Math.sin(seed) * 10000
    return x - Math.floor(x)
  }
  
  const players = []
  for (let i = 1; i <= 62; i++) {
    const firstName = firstNames[Math.floor(seedRandom(i * 123) * firstNames.length)]
    const lastName = lastNames[Math.floor(seedRandom(i * 456) * lastNames.length)]
    const position = positions[Math.floor(seedRandom(i * 789) * positions.length)]
    const team = nflTeams[Math.floor(seedRandom(i * 101) * nflTeams.length)]
    const status = statuses[Math.floor(seedRandom(i * 202) * statuses.length)]
    const rosterStatus = rosterStatuses[i - 1] || 'bench'
    const netppg = (seedRandom(i * 303) * 25 + 2).toFixed(1)
    const stdev = (seedRandom(i * 404) * 8 + 1).toFixed(1)
    const byeWeek = Math.floor(seedRandom(i * 505) * 18) + 1 // Week 1-18
    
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

// Fetch teams and load roster
const fetchTeams = async () => {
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
  }
}

// Function to load roster data for specific team
const loadRoster = async () => {
  if (!teamId.value) {
    roster.value = []
    loading.value = false
    return
  }
  
  loading.value = true
  error.value = ''
  
  try {
    console.log('Loading roster for team:', teamId.value)
    const response = await $fetch(`/api/players/${teamId.value}`)
    
    if (response.success) {
      roster.value = response.data
      selectedTeam.value = teamId.value
      console.log(`Loaded ${response.data.length} players for team ${teamId.value}`)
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
    selectedTeam.value = teamId.value
  } finally {
    loading.value = false
  }
}

// Load teams and roster when component mounts
onMounted(async () => {
  await fetchTeams()
  await loadRoster()
})

// Page meta
definePageMeta({
  title: 'Team Roster'
})
</script>