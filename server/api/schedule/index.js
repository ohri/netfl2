import { executeQuery } from '../../utils/database.js'
import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const query = getQuery(event)
    const season = query.season || new Date().getFullYear()
    
    console.log('schedule/index.js: Fetching schedule data for season:', season)
    
    // Get connection
    if (!global.dbPool) {
      global.dbPool = await oracledb.createPool({
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
        connectString: process.env.DB_CONNECT_STRING,
        poolMin: 2,
        poolMax: 10
      })
    }
    
    connection = await global.dbPool.getConnection()
    console.log('schedule/index.js: Connection acquired')
    
    // Fetch all games for the season
    const gamesResult = await connection.execute(
      `BEGIN :return_code := schedule.fetch_games_byseason(:season, :games_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        season: season,
        games_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const gamesCursor = gamesResult.outBinds.games_cursor
    const games = await gamesCursor.getRows(1000) // Get all games
    await gamesCursor.close()
    
    console.log('schedule/index.js: Found', games.length, 'games')
    
    // Fetch all teams for team-based view
    const teamsResult = await connection.execute(
      `BEGIN :return_code := team.fetch_teams(:teams_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        teams_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const teamsCursor = teamsResult.outBinds.teams_cursor
    const teams = await teamsCursor.getRows(100)
    await teamsCursor.close()
    
    // Organize games by week
    const gamesByWeek = {}
    games.forEach(game => {
      const week = game.WEEK
      if (!gamesByWeek[week]) {
        gamesByWeek[week] = []
      }
      
      gamesByWeek[week].push({
        gameId: game.GAMEID,
        week: game.WEEK,
        visitingTeam: game.VISITINGTEAM,
        homeTeam: game.HOMETEAM,
        visitorScore: game.VISITORSCORE,
        homeScore: game.HOMESCORE,
        isComplete: game.VISITORSCORE !== null && game.HOMESCORE !== null,
        gameTime: game.GAMETIME
      })
    })
    
    // Convert to array format for frontend
    const byWeek = Object.keys(gamesByWeek)
      .sort((a, b) => parseInt(a) - parseInt(b))
      .map(weekNumber => ({
        weekNumber: parseInt(weekNumber),
        games: gamesByWeek[weekNumber]
      }))
    
    // Organize games by team
    const byTeam = teams.map(team => {
      const teamGames = games
        .filter(game => game.HOMETEAMID === team.TEAMID || game.VISITORTEAMID === team.TEAMID)
        .map(game => {
          const isHome = game.HOMETEAMID === team.TEAMID
          const opponent = isHome ? game.VISITINGTEAM : game.HOMETEAM
          const teamScore = isHome ? game.HOMESCORE : game.VISITORSCORE
          const opponentScore = isHome ? game.VISITORSCORE : game.HOMESCORE
          const isComplete = teamScore !== null && opponentScore !== null
          const teamWon = isComplete && teamScore > opponentScore
          
          return {
            gameId: game.GAMEID,
            week: game.WEEK,
            opponent,
            isHome,
            isComplete,
            teamScore,
            opponentScore,
            teamWon
          }
        })
        .sort((a, b) => a.week - b.week)
      
      return {
        teamId: team.TEAMID,
        teamName: team.TEAMNAME,
        games: teamGames
      }
    })
    
    const scheduleData = {
      season: parseInt(season),
      byWeek,
      byTeam
    }
    
    return {
      success: true,
      data: scheduleData
    }
    
  } catch (error) {
    console.error('schedule/index.js: Error:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch schedule data',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('schedule/index.js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('schedule/index.js: Error closing connection:', error)
      }
    }
  }
})