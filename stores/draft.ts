import { defineStore } from 'pinia'

export interface DraftPick {
  id: number
  round: number
  position: number
  season: number
  owningTeamId: number
  originalTeamId: number
  playerId?: number
  playerName?: string
  timeDue?: Date
  whoMadePick?: string
  comment?: string
  rating?: number
}

export interface DraftState {
  currentSeason: number
  currentRound: number
  isOpen: boolean
  picks: DraftPick[]
  loading: boolean
}

export const useDraftStore = defineStore('draft', {
  state: (): DraftState => ({
    currentSeason: 2025,
    currentRound: 1,
    isOpen: false,
    picks: [],
    loading: false
  }),

  getters: {
    getCurrentRoundPicks: (state) => {
      return state.picks.filter(pick => pick.round === state.currentRound)
    },
    
    getPicksByTeam: (state) => {
      return (teamId: number) => state.picks.filter(pick => pick.owningTeamId === teamId)
    },
    
    getNextPick: (state) => {
      return state.picks.find(pick => !pick.playerId && pick.round === state.currentRound)
    }
  },

  actions: {
    async fetchDraftStatus() {
      this.loading = true
      try {
        // Call Oracle database package: DRAFT.get_draft_status()
        // This would be replaced with actual API call
        console.log('Fetching draft status...')
        this.isOpen = true
      } catch (error) {
        console.error('Error fetching draft status:', error)
      } finally {
        this.loading = false
      }
    },

    async fetchPicksByRound(season: number, round: number) {
      this.loading = true
      try {
        // Call Oracle database package: DRAFT.fetch_picks_by_round()
        console.log(`Fetching picks for season ${season}, round ${round}`)
        // Mock data for now
        this.picks = []
      } catch (error) {
        console.error('Error fetching picks:', error)
      } finally {
        this.loading = false
      }
    },

    async makeDraftPick(pickId: number, playerId: number, comment?: string) {
      try {
        // Call Oracle database package: DRAFT.draft_player()
        console.log(`Making pick ${pickId} for player ${playerId}`)
        // Update local state
        const pick = this.picks.find(p => p.id === pickId)
        if (pick) {
          pick.playerId = playerId
          pick.comment = comment
        }
      } catch (error) {
        console.error('Error making draft pick:', error)
        throw error
      }
    }
  }
})