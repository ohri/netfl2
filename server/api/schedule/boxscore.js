import { executeQuery } from '../../utils/database.js'
import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const query = getQuery(event)
    const gameId = query.gameId
    
    if (!gameId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Game ID is required'
      })
    }

    console.log('boxscore.js: Fetching game data for gameId:', gameId)
    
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
    console.log('boxscore.js: Connection acquired')
    
    // Fetch game details
    const gameResult = await connection.execute(
      `BEGIN :return_code := schedule.fetch_game_byid(:game_id, :game_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: gameId,
        game_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const gameCursor = gameResult.outBinds.game_cursor
    const gameRows = await gameCursor.getRows(1)
    await gameCursor.close()
    
    if (gameRows.length === 0) {
      throw createError({
        statusCode: 404,
        statusMessage: 'Game not found'
      })
    }
    
    const game = gameRows[0]
    console.log('boxscore.js: Game data:', game)
    
    // Calculate team totals
    const homeOffensive = await connection.execute(
      `SELECT stats.calc_offensive_total(:game_id, :team_id) as total FROM dual`,
      {
        game_id: gameId,
        team_id: game.HOMETEAMID
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const homeDefensive = await connection.execute(
      `SELECT stats.calc_defensive_total(:game_id, :team_id) as total FROM dual`,
      {
        game_id: gameId,
        team_id: game.HOMETEAMID
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const awayOffensive = await connection.execute(
      `SELECT stats.calc_offensive_total(:game_id, :team_id) as total FROM dual`,
      {
        game_id: gameId,
        team_id: game.VISITORTEAMID
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const awayDefensive = await connection.execute(
      `SELECT stats.calc_defensive_total(:game_id, :team_id) as total FROM dual`,
      {
        game_id: gameId,
        team_id: game.VISITORTEAMID
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    // Fetch player scores for home team
    const homeOffensiveResult = await connection.execute(
      `BEGIN :return_code := stats.fetch_offensive_scores(:game_id, :team_id, :cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: gameId,
        team_id: game.HOMETEAMID,
        cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const homeOffensiveCursor = homeOffensiveResult.outBinds.cursor
    const homeOffensivePlayers = await homeOffensiveCursor.getRows(100)
    await homeOffensiveCursor.close()
    
    const homeDefensiveResult = await connection.execute(
      `BEGIN :return_code := stats.fetch_defensive_scores(:game_id, :team_id, :cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: gameId,
        team_id: game.HOMETEAMID,
        cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const homeDefensiveCursor = homeDefensiveResult.outBinds.cursor
    const homeDefensivePlayers = await homeDefensiveCursor.getRows(100)
    await homeDefensiveCursor.close()
    
    // Fetch player scores for away team
    const awayOffensiveResult = await connection.execute(
      `BEGIN :return_code := stats.fetch_offensive_scores(:game_id, :team_id, :cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: gameId,
        team_id: game.VISITORTEAMID,
        cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const awayOffensiveCursor = awayOffensiveResult.outBinds.cursor
    const awayOffensivePlayers = await awayOffensiveCursor.getRows(100)
    await awayOffensiveCursor.close()
    
    const awayDefensiveResult = await connection.execute(
      `BEGIN :return_code := stats.fetch_defensive_scores(:game_id, :team_id, :cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: gameId,
        team_id: game.VISITORTEAMID,
        cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    )
    
    const awayDefensiveCursor = awayDefensiveResult.outBinds.cursor
    const awayDefensivePlayers = await awayDefensiveCursor.getRows(100)
    await awayDefensiveCursor.close()
    
    // Calculate scores based on the original formula
    const homeOff = homeOffensive.rows[0]?.TOTAL || 0
    const homeDef = homeDefensive.rows[0]?.TOTAL || 0
    const awayOff = awayOffensive.rows[0]?.TOTAL || 0
    const awayDef = awayDefensive.rows[0]?.TOTAL || 0
    
    const hAdd = (homeDef > awayOff) ? (homeDef - awayOff) : 0
    const vAdd = (awayDef > homeOff) ? (awayDef - homeOff) : 0
    
    const homeScore = (awayDef > (homeOff + hAdd)) ? 0 : Math.round((hAdd + homeOff - awayDef) / 2)
    const awayScore = (homeDef > (awayOff + vAdd)) ? 0 : Math.round((vAdd + awayOff - homeDef) / 2)
    
    // Helper function to sort players by traditional football positions and status
    const sortPlayers = (offensivePlayers, defensivePlayers) => {
      // Traditional offensive position order
      const offensivePositionOrder = ['QB', 'RB', 'WR', 'TE', 'K']
      
      // Status priority
      const statusPriority = {
        'S': 1,    // Starter
        'B': 2,    // Backup  
        'I': 3     // Inactive
      }
      
      const sortPlayerGroup = (players) => {
        return players.sort((a, b) => {
          // First sort by status priority
          const aStatusPriority = statusPriority[a.status] || 4
          const bStatusPriority = statusPriority[b.status] || 4
          
          if (aStatusPriority !== bStatusPriority) {
            return aStatusPriority - bStatusPriority
          }
          
          // Within same status, maintain database order (which likely follows position/depth chart)
          return 0
        })
      }
      
      // Sort offensive players maintaining their relative order but grouped by status
      const sortedOffensive = sortPlayerGroup(offensivePlayers.map(p => ({
        ...p,
        type: 'O'
      })))
      
      // Sort defensive players maintaining their relative order but grouped by status  
      const sortedDefensive = sortPlayerGroup(defensivePlayers.map(p => ({
        ...p,
        type: 'D'
      })))
      
      // Return offensive players first, then defensive players
      return [...sortedOffensive, ...sortedDefensive]
    }

    // Format response
    const boxScoreData = {
      gameId: game.GAMEID,
      week: game.WEEK,
      gameTime: game.GAMETIME,
      homeTeam: {
        name: game.HOME,
        teamId: game.HOMETEAMID,
        offense: homeOff,
        defense: homeDef,
        score: homeScore,
        players: sortPlayers(
          homeOffensivePlayers.map(p => ({
            id: p.PLAYERID || p.ID,
            name: p.PLAYER,
            status: p.STATUS,
            points: p.CONTRIBUTION,
            isHeadBack: p.ISHB === 1
          })),
          homeDefensivePlayers.map(p => ({
            id: p.PLAYERID || p.ID,
            name: p.PLAYER,
            status: p.STATUS,
            points: p.CONTRIBUTION,
            isHeadBack: false
          }))
        )
      },
      awayTeam: {
        name: game.VISITOR,
        teamId: game.VISITORTEAMID,
        offense: awayOff,
        defense: awayDef,
        score: awayScore,
        players: sortPlayers(
          awayOffensivePlayers.map(p => ({
            id: p.PLAYERID || p.ID,
            name: p.PLAYER,
            status: p.STATUS,
            points: p.CONTRIBUTION,
            isHeadBack: p.ISHB === 1
          })),
          awayDefensivePlayers.map(p => ({
            id: p.PLAYERID || p.ID,
            name: p.PLAYER,
            status: p.STATUS,
            points: p.CONTRIBUTION,
            isHeadBack: false
          }))
        )
      },
      recap: null // We can add recap functionality later
    }
    
    return {
      success: true,
      data: boxScoreData
    }
    
  } catch (error) {
    console.error('boxscore.js: Error:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch box score data',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('boxscore.js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('boxscore.js: Error closing connection:', error)
      }
    }
  }
})