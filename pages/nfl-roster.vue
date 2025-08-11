<template>
  <div class="container mx-auto px-4 py-6">
    <div class="mb-6">
      <h1 class="text-3xl font-bold text-gray-900 mb-4">NFL Team Roster</h1>
      
      <div class="mb-4">
        <label for="team-select" class="block text-sm font-medium text-gray-700 mb-2">
          Select NFL Team:
        </label>
        <select 
          id="team-select"
          v-model="selectedTeamId" 
          @change="fetchRoster"
          class="block w-full max-w-xs px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:outline-none focus:ring-blue-500 focus:border-blue-500"
        >
          <option value="">Choose a team...</option>
          <option v-for="team in teams" :key="team.OID" :value="team.OID">
            {{ team.TEAMNAME }}
          </option>
        </select>
      </div>
    </div>

    <div v-if="selectedTeam && players.length > 0" class="bg-white shadow rounded-lg overflow-hidden">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-xl font-semibold text-gray-900">
          {{ selectedTeam.TEAMNAME }} 
          <span v-if="selectedTeam.BYEWEEK" class="text-sm text-gray-600">
            (Bye Week: {{ selectedTeam.BYEWEEK }})
          </span>
        </h2>
      </div>
      
      <div class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Name
              </th>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Pos
              </th>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Fantasy Team
              </th>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Avg Points
              </th>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Std Dev
              </th>
              <th class="px-4 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Status
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="(player, index) in players" :key="player.OID" 
                :class="index % 2 === 0 ? 'bg-white' : 'bg-gray-50'">
              <td class="px-4 py-2 text-sm font-medium text-gray-900">
                <NuxtLink :to="`/players/${player.OID}`" class="text-blue-600 hover:text-blue-800 hover:underline">
                  {{ player.PLAYER }}
                </NuxtLink>
              </td>
              <td class="px-4 py-2 text-sm text-gray-700">
                {{ player.Position }}
              </td>
              <td class="px-4 py-2 text-sm text-gray-700">
                {{ player.TEAMABBREV || 'Free Agent' }}
              </td>
              <td class="px-4 py-2 text-sm text-gray-700">
                {{ formatPoints(player.AveragePoints) }}
              </td>
              <td class="px-4 py-2 text-sm text-gray-700">
                {{ formatStdDev(player.STDDEV) }}
              </td>
              <td class="px-4 py-2 text-sm">
                <span v-if="player.ISONINJUREDRESERVE === 1" 
                      class="inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-red-100 text-red-800">
                  IR
                </span>
                <span v-else-if="player.INJURYSTATUS && player.INJURYSTATUS !== 'Active'" 
                      class="inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-yellow-100 text-yellow-800">
                  {{ player.INJURYSTATUS }}
                </span>
                <span v-else class="inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-green-100 text-green-800">
                  Active
                </span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div v-else-if="selectedTeamId && players.length === 0 && !loading" 
         class="text-center py-8 text-gray-500">
      No players found for this team.
    </div>

    <div v-if="loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-gray-600">Loading...</p>
    </div>
  </div>
</template>

<script setup>
const selectedTeamId = ref('')
const selectedTeam = ref(null)
const teams = ref([])
const players = ref([])
const loading = ref(false)

onMounted(async () => {
  await fetchTeams()
})

async function fetchTeams() {
  try {
    const { data } = await $fetch('/api/nfl-teams')
    teams.value = data
  } catch (error) {
    console.error('Error fetching teams:', error)
  }
}

async function fetchRoster() {
  if (!selectedTeamId.value) {
    players.value = []
    selectedTeam.value = null
    return
  }

  loading.value = true
  try {
    const [teamResponse, playersResponse] = await Promise.all([
      $fetch(`/api/nfl-teams/${selectedTeamId.value}`),
      $fetch(`/api/nfl-teams/${selectedTeamId.value}/roster`)
    ])
    
    selectedTeam.value = teamResponse.data
    players.value = playersResponse.data
  } catch (error) {
    console.error('Error fetching roster:', error)
    players.value = []
    selectedTeam.value = null
  } finally {
    loading.value = false
  }
}

function formatPoints(points) {
  if (!points || points === '0' || points === 0) return '0.0'
  return parseFloat(points).toFixed(1)
}

function formatStdDev(stddev) {
  if (!stddev) return '0.00'
  return parseFloat(stddev).toFixed(2)
}

useSeoMeta({
  title: 'NFL Team Roster - NetFL',
  description: 'View NFL team rosters and player information'
})
</script>