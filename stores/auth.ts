import { defineStore } from 'pinia'

export interface User {
  id: number
  username: string
  email?: string
  teamId?: number
  teamName?: string
  isAdmin: boolean
}

export interface AuthState {
  user: User | null
  isAuthenticated: boolean
  loading: boolean
}

export const useAuthStore = defineStore('auth', {
  state: (): AuthState => ({
    user: null,
    isAuthenticated: false,
    loading: false
  }),

  getters: {
    isAdmin: (state) => state.user?.isAdmin || false,
    userTeamId: (state) => state.user?.teamId,
    userTeamName: (state) => state.user?.teamName
  },

  actions: {
    async login(username: string, password: string) {
      this.loading = true
      try {
        // This would call your authentication API
        console.log(`Logging in user: ${username}`)
        
        // Mock successful login
        this.user = {
          id: 1,
          username,
          email: `${username}@example.com`,
          teamId: 1,
          teamName: 'Mock Team',
          isAdmin: false
        }
        this.isAuthenticated = true
      } catch (error) {
        console.error('Login error:', error)
        throw error
      } finally {
        this.loading = false
      }
    },

    async logout() {
      this.user = null
      this.isAuthenticated = false
    },

    async fetchUserProfile() {
      if (!this.isAuthenticated) return
      
      try {
        // Fetch updated user profile from API
        console.log('Fetching user profile...')
      } catch (error) {
        console.error('Error fetching user profile:', error)
      }
    }
  }
})