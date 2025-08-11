import oracledb from 'oracledb'

async function executeProcedure(connection, sql, binds, name) {
  const timeoutPromise = new Promise((_, reject) => 
    setTimeout(() => reject(new Error(`${name} timeout after 15 seconds`)), 15000)
  )
  
  const queryPromise = connection.execute(sql, binds, { 
    outFormat: oracledb.OUT_FORMAT_OBJECT,
    autoCommit: false
  })
  
  const result = await Promise.race([queryPromise, timeoutPromise])
  
  if (result.outBinds) {
    for (const [key, cursor] of Object.entries(result.outBinds)) {
      if (cursor && typeof cursor.getRows === 'function') {
        const rows = await cursor.getRows(1000)
        await cursor.close()
        result.outBinds[key] = rows
      }
    }
  }
  
  return result
}

async function executeFunction(connection, sql, binds, name) {
  const timeoutPromise = new Promise((_, reject) => 
    setTimeout(() => reject(new Error(`${name} timeout after 15 seconds`)), 15000)
  )
  
  const queryPromise = connection.execute(sql, binds, { 
    outFormat: oracledb.OUT_FORMAT_OBJECT,
    autoCommit: false
  })
  
  const result = await Promise.race([queryPromise, timeoutPromise])
  return result
}

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const gameId = getRouterParam(event, 'gameId')
    
    if (!gameId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Game ID is required'
      })
    }
    
    console.log('boxscore/[gameId].get.ts: Fetching boxscore for game:', gameId)
    
    // Get database connection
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
    
    // 1. Get game details
    const gameResult = await executeProcedure(
      connection,
      `BEGIN :return_code := schedule.fetch_game_byid(:game_id, :game_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        game_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_game_byid'
    )
    
    if (!gameResult.outBinds.game_cursor || gameResult.outBinds.game_cursor.length === 0) {
      throw createError({
        statusCode: 404,
        statusMessage: 'Game not found'
      })
    }
    
    const game = gameResult.outBinds.game_cursor[0]
    const homeTeamId = game.HOMETEAMID
    const awayTeamId = game.VISITORTEAMID
    
    console.log('Game found:', {
      homeTeam: game.HOME,
      awayTeam: game.VISITOR,
      week: game.WEEK,
      season: game.SEASON
    })
    
    // 2. Calculate team stats (offensive and defensive totals)
    const homeOffResult = await executeFunction(
      connection,
      `BEGIN :total := stats.calc_offensive_total(:game_id, :team_id); END;`,
      {
        total: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: homeTeamId
      },
      'calc_offensive_total_home'
    )
    
    const homeDefResult = await executeFunction(
      connection,
      `BEGIN :total := stats.calc_defensive_total(:game_id, :team_id); END;`,
      {
        total: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: homeTeamId
      },
      'calc_defensive_total_home'
    )
    
    const awayOffResult = await executeFunction(
      connection,
      `BEGIN :total := stats.calc_offensive_total(:game_id, :team_id); END;`,
      {
        total: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: awayTeamId
      },
      'calc_offensive_total_away'
    )
    
    const awayDefResult = await executeFunction(
      connection,
      `BEGIN :total := stats.calc_defensive_total(:game_id, :team_id); END;`,
      {
        total: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: awayTeamId
      },
      'calc_defensive_total_away'
    )
    
    const homeOff = homeOffResult.outBinds.total || 0
    const homeDef = homeDefResult.outBinds.total || 0
    const awayOff = awayOffResult.outBinds.total || 0
    const awayDef = awayDefResult.outBinds.total || 0
    
    // 3. Calculate final scores using the same algorithm as the Perl code
    const hAdd = (homeDef > awayOff) ? (homeDef - awayOff) : 0
    const vAdd = (awayDef > homeOff) ? (awayDef - homeOff) : 0
    
    const hScore = (awayDef > (homeOff + hAdd)) ? 0 : Math.round(((hAdd + homeOff - awayDef) / 2) + 0.5)
    const vScore = (homeDef > (awayOff + vAdd)) ? 0 : Math.round(((vAdd + awayOff - homeDef) / 2) + 0.5)
    
    // 4. Get player scores for both teams
    const homeStartersResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_starter_scores(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: homeTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_starter_scores_home'
    )
    
    const awayStartersResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_starter_scores(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: awayTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_starter_scores_away'
    )
    
    const homeBackupsResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_backup_scores(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: homeTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_backup_scores_home'
    )
    
    const awayBackupsResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_backup_scores(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: awayTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_backup_scores_away'
    )
    
    const homeInactivesResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_inactives(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: homeTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_inactives_home'
    )
    
    const awayInactivesResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_inactives(:game_id, :team_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        game_id: parseInt(gameId),
        team_id: awayTeamId,
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_inactives_away'
    )
    
    // 5. Get team records
    const homeRecordResult = await executeProcedure(
      connection,
      `BEGIN :return_code := schedule.fetch_team_record(:team_id, :season, :record_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        team_id: homeTeamId,
        season: game.SEASON,
        record_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_team_record_home'
    )
    
    const awayRecordResult = await executeProcedure(
      connection,
      `BEGIN :return_code := schedule.fetch_team_record(:team_id, :season, :record_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        team_id: awayTeamId,
        season: game.SEASON,
        record_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_team_record_away'
    )
    
    // 6. Get game recap
    let recap = null
    try {
      const recapResult = await executeFunction(
        connection,
        `BEGIN :recap := story.generate(:game_id, 'Recap'); END;`,
        {
          recap: { type: oracledb.STRING, dir: oracledb.BIND_OUT, maxSize: 4000 },
          game_id: parseInt(gameId)
        },
        'generate_recap'
      )
      recap = recapResult.outBinds.recap
    } catch (error) {
      console.warn('Could not fetch game recap:', error.message)
    }
    
    // Format the response
    const boxscore = {
      gameId: parseInt(gameId),
      game: {
        week: game.WEEK,
        season: game.SEASON,
        gameDate: game.GAMEDATE,
        gameTime: game.GAMETIME
      },
      homeTeam: {
        id: homeTeamId,
        name: game.HOME,
        abbreviation: game.HOMETEAMABBREV,
        offense: homeOff,
        defense: homeDef,
        total: homeOff + homeDef,
        score: hScore,
        record: {
          wins: homeRecordResult.outBinds.record_cursor?.[0]?.WINS || 0,
          losses: homeRecordResult.outBinds.record_cursor?.[0]?.LOSSES || 0
        },
        starters: homeStartersResult.outBinds.stats_cursor || [],
        backups: homeBackupsResult.outBinds.stats_cursor || [],
        inactives: homeInactivesResult.outBinds.stats_cursor || []
      },
      awayTeam: {
        id: awayTeamId,
        name: game.VISITOR,
        abbreviation: game.VISITORTEAMABBREV,
        offense: awayOff,
        defense: awayDef,
        total: awayOff + awayDef,
        score: vScore,
        record: {
          wins: awayRecordResult.outBinds.record_cursor?.[0]?.WINS || 0,
          losses: awayRecordResult.outBinds.record_cursor?.[0]?.LOSSES || 0
        },
        starters: awayStartersResult.outBinds.stats_cursor || [],
        backups: awayBackupsResult.outBinds.stats_cursor || [],
        inactives: awayInactivesResult.outBinds.stats_cursor || []
      },
      recap: recap,
      winner: hScore > vScore ? 'home' : (vScore > hScore ? 'away' : 'tie')
    }
    
    return {
      success: true,
      data: boxscore
    }
    
  } catch (error) {
    console.error('boxscore/[gameId].get.ts: Error fetching boxscore:', error)
    
    if (error.statusCode) {
      throw error
    }
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch boxscore',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        await connection.close()
      } catch (error) {
        console.error('Error closing connection:', error)
      }
    }
  }
})