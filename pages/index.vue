<template>
  <div>
    <div class="text-center mb-8">
      <h1 class="text-4xl font-bold text-gray-900 mb-4">
        Welcome to NetFL
      </h1>
      <p class="text-xl text-gray-600">
        Netional Football League - Dynasty Fantasy Football
      </p>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
      <!-- Current Season Status -->
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-xl font-semibold mb-4">Season Status</h2>
        <div class="space-y-2">
          <p class="text-gray-600">Current Week: <span class="font-medium">{{ currentWeek }}</span></p>
          <p class="text-gray-600">Season: <span class="font-medium">{{ currentSeason }}</span></p>
          <p class="text-gray-600">Status: <span class="font-medium text-green-600">{{ seasonStatus }}</span></p>
        </div>
      </div>

      <!-- Draft Status -->
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-xl font-semibold mb-4">Draft Status</h2>
        <div class="space-y-2">
          <p class="text-gray-600">Current Round: <span class="font-medium">{{ draftRound }}</span></p>
          <p class="text-gray-600">Next Pick: <span class="font-medium">{{ nextPick }}</span></p>
          <p class="text-gray-600">Time Due: <span class="font-medium">{{ pickDue }}</span></p>
        </div>
      </div>

      <!-- Quick Stats -->
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-xl font-semibold mb-4">League Stats</h2>
        <div class="space-y-2">
          <p class="text-gray-600">Total Teams: <span class="font-medium">16</span></p>
          <p class="text-gray-600">Active Players: <span class="font-medium">{{ totalPlayers }}</span></p>
          <p class="text-gray-600">Trades This Week: <span class="font-medium">{{ tradesThisWeek }}</span></p>
        </div>
      </div>
    </div>

    <!-- Current News Section -->
    <div class="mt-8">
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-2xl font-semibold mb-6">Current News</h2>
        <div class="space-y-6">
          <article v-for="article in news" :key="article.id" class="border-b border-gray-200 last:border-b-0 pb-4 last:pb-0">
            <div class="flex items-start justify-between">
              <div class="flex-1">
                <h3 class="text-lg font-semibold text-gray-900 mb-2">{{ article.title }}</h3>
                <p class="text-gray-600 mb-3">{{ article.summary }}</p>
                <div class="flex items-center text-sm text-gray-500">
                  <span class="bg-blue-100 text-blue-800 px-2 py-1 rounded text-xs font-medium mr-3">{{ article.category }}</span>
                  <span>{{ article.date }}</span>
                  <span class="mx-2">•</span>
                  <span>{{ article.source }}</span>
                </div>
              </div>
              <div v-if="article.image" class="ml-4 flex-shrink-0">
                <img :src="article.image" :alt="article.title" class="w-24 h-24 object-cover rounded-lg">
              </div>
            </div>
          </article>
        </div>
      </div>
    </div>

    <!-- Quick Actions -->
    <div class="mt-8 grid grid-cols-2 md:grid-cols-4 gap-4">
      <NuxtLink to="/draft" class="bg-blue-600 text-white p-4 rounded-lg text-center hover:bg-blue-700">
        View Draft
      </NuxtLink>
      <NuxtLink to="/roster" class="bg-green-600 text-white p-4 rounded-lg text-center hover:bg-green-700">
        Rosters
      </NuxtLink>
      <NuxtLink to="/standings" class="bg-purple-600 text-white p-4 rounded-lg text-center hover:bg-purple-700">
        Standings
      </NuxtLink>
      <NuxtLink to="/trades" class="bg-orange-600 text-white p-4 rounded-lg text-center hover:bg-orange-700">
        Trades
      </NuxtLink>
    </div>

    <!-- Additional Actions -->
    <div class="mt-4 grid grid-cols-2 md:grid-cols-4 gap-4">
      <NuxtLink to="/nfl-roster" class="bg-red-600 text-white p-4 rounded-lg text-center hover:bg-red-700">
        NFL Rosters
      </NuxtLink>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'

// Season data - will be replaced with database calls
const currentWeek = ref(1)
const currentSeason = ref(2025)
const seasonStatus = ref('Active')
const draftRound = ref(1)
const nextPick = ref('Team Alpha')
const pickDue = ref('2:30 PM')
const totalPlayers = ref(992)
const tradesThisWeek = ref(3)

// News data - will be replaced with API calls
const news = ref([
  {
    id: 1,
    title: 'Week 1 Injury Report: Key Players to Watch',
    summary: 'Several star players listed on injury reports ahead of the season opener, including potential impacts on fantasy lineups.',
    category: 'Injuries',
    date: 'Today, 2:15 PM',
    source: 'NFL News',
    image: null
  },
  {
    id: 2,
    title: 'Trade Deadline Approaching: Market Heating Up',
    summary: 'Multiple teams are actively shopping players as the trade deadline approaches. Several blockbuster deals rumored to be in the works.',
    category: 'Trades',
    date: 'Today, 11:30 AM',
    source: 'NetFL Updates',
    image: null
  },
  {
    id: 3,
    title: 'Rookie Watch: Top Performers in Preseason',
    summary: 'Analysis of rookie performances and their potential fantasy impact for the upcoming season.',
    category: 'Rookies',
    date: 'Yesterday, 4:45 PM',
    source: 'Fantasy Focus',
    image: null
  },
  {
    id: 4,
    title: 'League Rule Changes for 2025 Season',
    summary: 'Important updates to scoring rules and roster requirements that will affect all team managers this season.',
    category: 'League News',
    date: 'Yesterday, 1:20 PM',
    source: 'NetFL Admin',
    image: null
  },
  {
    id: 5,
    title: 'Draft Analysis: Best and Worst Picks So Far',
    summary: 'Early analysis of draft picks and their projected value based on current ADP and expert rankings.',
    category: 'Draft',
    date: '2 days ago',
    source: 'Draft Central',
    image: null
  }
])
</script>