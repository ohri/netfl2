<template>
  <div>
    <!-- Header -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-3xl font-bold text-gray-900 mb-2">Make Your Pick</h1>
          <p class="text-gray-600">
            Pick {{ currentPick.pickNumber }} - Round {{ currentPick.round }}, Pick {{ currentPick.pickInRound }}
          </p>
          <p class="text-gray-600 mt-1">
            {{ currentPick.teamName }} ({{ currentPick.owner }})
          </p>
        </div>
        <div>
          <NuxtLink to="/draft" class="bg-gray-600 text-white px-4 py-2 rounded-lg hover:bg-gray-700 font-medium">
            Back to Draft
          </NuxtLink>
        </div>
      </div>
    </div>

    <!-- Search and Filters -->
    <div class="bg-white rounded-lg shadow p-6 mb-6">
      <h2 class="text-lg font-semibold text-gray-900 mb-4">Find Your Player</h2>
      <div class="grid grid-cols-1 md:grid-cols-5 gap-4">
        <!-- Search -->
        <div class="md:col-span-2">
          <label for="search" class="block text-sm font-medium text-gray-700 mb-2">Search Players</label>
          <input
            v-model="searchQuery"
            type="text"
            id="search"
            placeholder="Search by name..."
            class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
          >
        </div>
        
        <!-- Position Filter -->
        <div>
          <label for="position" class="block text-sm font-medium text-gray-700 mb-2">Position</label>
          <select v-model="positionFilter" id="position" class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500">
            <option value="">All Positions</option>
            <option value="QB">Quarterback</option>
            <option value="RB">Running Back</option>
            <option value="WR">Wide Receiver</option>
            <option value="TE">Tight End</option>
            <option value="K">Kicker</option>
            <option value="DST">Defense/ST</option>
          </select>
        </div>
        
        <!-- Team Filter -->
        <div>
          <label for="team" class="block text-sm font-medium text-gray-700 mb-2">NFL Team</label>
          <select v-model="teamFilter" id="team" class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500">
            <option value="">All Teams</option>
            <option v-for="team in nflTeams" :key="team" :value="team">{{ team }}</option>
          </select>
        </div>
        
        <!-- Sort By -->
        <div>
          <label for="sortBy" class="block text-sm font-medium text-gray-700 mb-2">Sort By</label>
          <select v-model="sortBy" id="sortBy" class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500">
            <option value="rank">Overall Rank</option>
            <option value="name">Player Name</option>
            <option value="projectedPPG">Projected PPG</option>
            <option value="position">Position</option>
          </select>
        </div>
      </div>
      
      <!-- Quick Position Filters -->
      <div class="mt-4">
        <div class="flex flex-wrap gap-2">
          <button 
            @click="positionFilter = ''"
            :class="positionFilter === '' ? 'bg-blue-600 text-white' : 'bg-gray-200 text-gray-700 hover:bg-gray-300'"
            class="px-3 py-1 rounded-md text-sm font-medium"
          >
            All
          </button>
          <button 
            v-for="pos in ['QB', 'RB', 'WR', 'TE', 'K', 'DST']" 
            :key="pos"
            @click="positionFilter = pos"
            :class="positionFilter === pos ? 'bg-blue-600 text-white' : 'bg-gray-200 text-gray-700 hover:bg-gray-300'"
            class="px-3 py-1 rounded-md text-sm font-medium"
          >
            {{ pos }}
          </button>
        </div>
      </div>
    </div>

    <!-- Player Selection Grid -->
    <div class="bg-white rounded-lg shadow">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Available Players ({{ filteredPlayers.length }})</h2>
      </div>
      
      <div class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Rank</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Player</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Position</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">NFL Team</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Bye Week</th>
              <th class="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Proj PPG</th>
              <th class="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">Action</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="player in paginatedPlayers" :key="player.id" 
                class="hover:bg-gray-50"
                :class="selectedPlayer?.id === player.id ? 'bg-blue-50 border-l-4 border-blue-500' : ''">
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">{{ player.rank }}</td>
              <td class="px-4 py-3 whitespace-nowrap">
                <div class="text-sm font-medium text-gray-900">{{ player.name }}</div>
                <div class="text-sm text-gray-500">{{ player.experience }}</div>
              </td>
              <td class="px-4 py-3 whitespace-nowrap">
                <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium"
                      :class="getPositionColor(player.position)">
                  {{ player.position }}
                </span>
              </td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-900">{{ player.nflTeam }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-gray-500">{{ player.byeWeek }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-sm text-right text-gray-900">{{ player.projectedPPG }}</td>
              <td class="px-4 py-3 whitespace-nowrap text-center">
                <button 
                  @click="selectPlayer(player)"
                  class="bg-blue-600 text-white px-3 py-1 rounded text-sm hover:bg-blue-700 font-medium"
                  :class="selectedPlayer?.id === player.id ? 'bg-green-600 hover:bg-green-700' : ''"
                >
                  {{ selectedPlayer?.id === player.id ? 'Selected' : 'Select' }}
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- Pagination -->
      <div class="px-6 py-4 border-t border-gray-200">
        <div class="flex items-center justify-between">
          <div class="text-sm text-gray-500">
            Showing {{ (currentPage - 1) * playersPerPage + 1 }} to 
            {{ Math.min(currentPage * playersPerPage, filteredPlayers.length) }} of 
            {{ filteredPlayers.length }} players
          </div>
          <div class="flex space-x-2">
            <button 
              @click="previousPage"
              :disabled="currentPage === 1"
              class="px-3 py-1 border border-gray-300 rounded text-sm hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              Previous
            </button>
            <button 
              @click="nextPage"
              :disabled="currentPage >= totalPages"
              class="px-3 py-1 border border-gray-300 rounded text-sm hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              Next
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Confirm Selection -->
    <div v-if="selectedPlayer" class="fixed bottom-6 right-6 bg-white rounded-lg shadow-lg border border-gray-200 p-6 max-w-md">
      <h3 class="text-lg font-semibold text-gray-900 mb-3">Confirm Your Pick</h3>
      <div class="space-y-2 mb-4">
        <div class="flex justify-between">
          <span class="text-gray-600">Player:</span>
          <span class="font-medium">{{ selectedPlayer.name }}</span>
        </div>
        <div class="flex justify-between">
          <span class="text-gray-600">Position:</span>
          <span class="font-medium">{{ selectedPlayer.position }}</span>
        </div>
        <div class="flex justify-between">
          <span class="text-gray-600">NFL Team:</span>
          <span class="font-medium">{{ selectedPlayer.nflTeam }}</span>
        </div>
        <div class="flex justify-between">
          <span class="text-gray-600">Projected PPG:</span>
          <span class="font-medium">{{ selectedPlayer.projectedPPG }}</span>
        </div>
        <div class="flex justify-between">
          <span class="text-gray-600">Bye Week:</span>
          <span class="font-medium">{{ selectedPlayer.byeWeek }}</span>
        </div>
      </div>
      
      <!-- Pick Comment -->
      <div class="mb-4">
        <label for="pickComment" class="block text-sm font-medium text-gray-700 mb-2">
          Pick Comment (Optional)
        </label>
        <textarea
          v-model="pickComment"
          id="pickComment"
          rows="3"
          placeholder="Add a comment about this pick..."
          class="block w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-sm"
        ></textarea>
        <p class="text-xs text-gray-500 mt-1">{{ pickComment.length }}/200 characters</p>
      </div>
      
      <div class="space-y-2">
        <button 
          @click="confirmPick"
          class="w-full bg-green-600 text-white px-4 py-2 rounded-lg hover:bg-green-700 font-medium"
        >
          Confirm Pick
        </button>
        <button 
          @click="cancelSelection"
          class="w-full bg-gray-300 text-gray-700 px-4 py-2 rounded-lg hover:bg-gray-400 font-medium"
        >
          Cancel
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'

// Get pick number from query parameter
const route = useRoute()
const pickNumber = computed(() => parseInt(route.query.pick) || 1)

// Current pick info
const currentPick = computed(() => {
  const pick = pickNumber.value
  const round = Math.ceil(pick / 16)
  const pickInRound = ((pick - 1) % 16) + 1
  
  const teams = [
    'Team Alpha', 'Team Beta', 'Team Gamma', 'Team Delta',
    'Team Epsilon', 'Team Zeta', 'Team Eta', 'Team Theta',
    'Team Iota', 'Team Kappa', 'Team Lambda', 'Team Mu',
    'Team Nu', 'Team Xi', 'Team Omicron', 'Team Pi'
  ]
  
  const owners = [
    'Alex Johnson', 'Sarah Davis', 'Mike Wilson', 'Emma Brown',
    'Chris Lee', 'Ashley Garcia', 'David Miller', 'Jessica Taylor',
    'Ryan Anderson', 'Lauren Thomas', 'Brandon White', 'Nicole Harris',
    'Jordan Clark', 'Megan Lewis', 'Tyler Robinson', 'Kayla Walker'
  ]
  
  return {
    pickNumber: pick,
    round,
    pickInRound,
    teamName: teams[pickInRound - 1],
    owner: owners[pickInRound - 1]
  }
})


// Search and filter state
const searchQuery = ref('')
const positionFilter = ref('')
const teamFilter = ref('')

// Selection state
const selectedPlayer = ref(null)
const pickComment = ref('')
const sortBy = ref('rank')

// Pagination
const currentPage = ref(1)
const playersPerPage = 25

// NFL Teams for filter
const nflTeams = ref([
  'ARI', 'ATL', 'BAL', 'BUF', 'CAR', 'CHI', 'CIN', 'CLE', 'DAL', 'DEN',
  'DET', 'GB', 'HOU', 'IND', 'JAX', 'KC', 'LV', 'LAC', 'LAR', 'MIA',
  'MIN', 'NE', 'NO', 'NYG', 'NYJ', 'PHI', 'PIT', 'SEA', 'SF', 'TB', 'TEN', 'WAS'
])

// Generate available players
const generateAvailablePlayers = () => {
  const positions = ['QB', 'RB', 'WR', 'TE', 'K', 'DST']
  const firstNames = ['Josh', 'Christian', 'Davante', 'Travis', 'Justin', 'Saquon', 'Tyreek', 'CeeDee', 'Lamar', 'Derrick', 'Stefon', 'Mark', 'Amon-Ra', 'Nick', 'Cooper', 'Aaron', 'Tom', 'Patrick', 'Jonathan', 'Alvin', 'DeAndre', 'Julio', 'Mike', 'Ezekiel', 'Leonard', 'George', 'Dak', 'Russell', 'Jalen', 'Kyler']
  const lastNames = ['Allen', 'McCaffrey', 'Adams', 'Kelce', 'Tucker', 'Barkley', 'Hill', 'Lamb', 'Jackson', 'Henry', 'Diggs', 'Andrews', 'St. Brown', 'Chubb', 'Kupp', 'Rodgers', 'Brady', 'Mahomes', 'Taylor', 'Kamara', 'Hopkins', 'Jones', 'Evans', 'Elliott', 'Fournette', 'Kittle', 'Prescott', 'Wilson', 'Hurts', 'Murray']
  const experiences = ['Rookie', '2nd Year', '3rd Year', 'Veteran', '5+ Years', '10+ Years']
  
  // Use deterministic "random" for consistency between server and client
  const seedRandom = (seed) => {
    const x = Math.sin(seed) * 10000
    return x - Math.floor(x)
  }
  
  const players = []
  for (let i = 1; i <= 500; i++) {
    const firstName = firstNames[Math.floor(seedRandom(i * 123) * firstNames.length)]
    const lastName = lastNames[Math.floor(seedRandom(i * 456) * lastNames.length)]
    const position = positions[Math.floor(seedRandom(i * 789) * positions.length)]
    const nflTeam = nflTeams.value[Math.floor(seedRandom(i * 101) * nflTeams.value.length)]
    const experience = experiences[Math.floor(seedRandom(i * 202) * experiences.length)]
    const byeWeek = Math.floor(seedRandom(i * 303) * 18) + 1
    const projectedPPG = (seedRandom(i * 404) * 25 + 5).toFixed(1)
    
    players.push({
      id: i,
      rank: i,
      name: `${firstName} ${lastName}`,
      position,
      nflTeam,
      experience,
      byeWeek,
      projectedPPG,
      available: true
    })
  }
  
  return players
}

const availablePlayers = ref(generateAvailablePlayers())

// Computed properties
const filteredPlayers = computed(() => {
  let filtered = availablePlayers.value.filter(player => player.available)
  
  // Search filter
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase()
    filtered = filtered.filter(player => 
      player.name.toLowerCase().includes(query)
    )
  }
  
  // Position filter
  if (positionFilter.value) {
    filtered = filtered.filter(player => player.position === positionFilter.value)
  }
  
  // Team filter
  if (teamFilter.value) {
    filtered = filtered.filter(player => player.nflTeam === teamFilter.value)
  }
  
  // Sort players
  filtered.sort((a, b) => {
    switch (sortBy.value) {
      case 'name':
        return a.name.localeCompare(b.name)
      case 'projectedPPG':
        return parseFloat(b.projectedPPG) - parseFloat(a.projectedPPG)
      case 'position':
        return a.position.localeCompare(b.position)
      case 'rank':
      default:
        return a.rank - b.rank
    }
  })
  
  return filtered
})

const totalPages = computed(() => Math.ceil(filteredPlayers.value.length / playersPerPage))

const paginatedPlayers = computed(() => {
  const start = (currentPage.value - 1) * playersPerPage
  const end = start + playersPerPage
  return filteredPlayers.value.slice(start, end)
})


// Player selection functions
const selectPlayer = (player) => {
  selectedPlayer.value = player
}

const cancelSelection = () => {
  selectedPlayer.value = null
  pickComment.value = ''
}

const confirmPick = () => {
  if (selectedPlayer.value) {
    // TODO: Submit pick to backend with comment
    console.log('Confirming pick:', selectedPlayer.value.name, 'Comment:', pickComment.value)
    // In real implementation, this would save to database
    alert(`Pick confirmed: ${selectedPlayer.value.name}${pickComment.value ? ' - ' + pickComment.value : ''}`)
    // Redirect to draft board
    navigateTo('/draft')
  }
}

// Pagination functions
const nextPage = () => {
  if (currentPage.value < totalPages.value) {
    currentPage.value++
  }
}

const previousPage = () => {
  if (currentPage.value > 1) {
    currentPage.value--
  }
}

// Helper functions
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


// Page meta
definePageMeta({
  title: 'Draft Selection'
})
</script>