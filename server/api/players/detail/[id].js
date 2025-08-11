import oracledb from 'oracledb'

async function executeProcedure(connection, sql, binds, name) {
  const timeoutPromise = new Promise((_, reject) => 
    setTimeout(() => reject(new Error(`${name} timeout after 10 seconds`)), 10000)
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

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const playerId = getRouterParam(event, 'id')
    
    if (!playerId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Player ID is required'
      })
    }
    
    console.log('players/detail/[id].js: Fetching comprehensive player details for ID:', playerId)
    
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
    
    // 1. Fetch basic player details
    const playerResult = await executeProcedure(
      connection,
      `BEGIN :return_code := player.fetch_player_byid(:player_id, :player_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        player_id: parseInt(playerId),
        player_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_player_byid'
    )
    
    if (!playerResult.outBinds.player_cursor || playerResult.outBinds.player_cursor.length === 0) {
      throw createError({
        statusCode: 404,
        statusMessage: 'Player not found'
      })
    }
    
    const player = playerResult.outBinds.player_cursor[0]
    
    // Get NFL team info if we have an nflTeamId
    let nflTeamInfo = null
    if (player.NFLTEAMID || player.REALTEAMID) {
      try {
        const teamId = player.NFLTEAMID || player.REALTEAMID
        const nflTeamResult = await executeProcedure(
          connection,
          `BEGIN team.fetch_nflteam(:team_id, :team_cursor); END;`,
          {
            team_id: teamId,
            team_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
          },
          'fetch_nflteam'
        )
        if (nflTeamResult.outBinds.team_cursor && nflTeamResult.outBinds.team_cursor.length > 0) {
          nflTeamInfo = nflTeamResult.outBinds.team_cursor[0]
        }
      } catch (error) {
        console.warn('Could not fetch NFL team info:', error.message)
      }
    }

    // 2. Fetch current season player data (for fantasy team and current stats)
    let currentSeasonData = null
    try {
      const currentPlayersResult = await executeProcedure(
        connection,
        `BEGIN :return_code := player.fetch_players(:players_cursor); END;`,
        {
          return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
          players_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_players'
      )
      
      // Find our player in the results
      if (currentPlayersResult.outBinds.players_cursor) {
        const allPlayers = currentPlayersResult.outBinds.players_cursor
        currentSeasonData = allPlayers.find(p => p.OID === parseInt(playerId))
        // Found current season data
      }
    } catch (error) {
      console.warn('Could not fetch current season data:', error.message)
    }

    // Get fantasy team info if we have currentSeasonData with NETFLTEAMID
    let fantasyTeamInfo = null
    if (currentSeasonData?.NETFLTEAMID) {
      try {
        const fantasyTeamResult = await executeProcedure(
          connection,
          `BEGIN :return_code := team.fetch_team_byid(:team_id, :team_cursor); END;`,
          {
            return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
            team_id: currentSeasonData.NETFLTEAMID,
            team_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
          },
          'fetch_fantasy_team'
        )
        if (fantasyTeamResult.outBinds.team_cursor && fantasyTeamResult.outBinds.team_cursor.length > 0) {
          fantasyTeamInfo = fantasyTeamResult.outBinds.team_cursor[0]
        }
      } catch (error) {
        console.warn('Could not fetch fantasy team info:', error.message)
      }
    }

    // 3. Fetch player history
    const historyResult = await executeProcedure(
      connection,
      `BEGIN player.fetch_history(:player_id, :history_cursor); END;`,
      {
        player_id: parseInt(playerId),
        history_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_history'
    )
    
    // 3. Fetch career stats/past averages
    const statsResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_past_averages(:player_id, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        player_id: parseInt(playerId),
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_past_averages'
    )
    
    // 4. Fetch game log (all player stats)
    const gamelogResult = await executeProcedure(
      connection,
      `BEGIN stats.fetch_all_player_stats(:player_id, :gamelog_cursor); END;`,
      {
        player_id: parseInt(playerId),
        gamelog_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_all_player_stats'
    )
    
    // 5. Fetch 3-year performance graph data
    const currentYear = new Date().getFullYear()
    const graphResult = await executeProcedure(
      connection,
      `BEGIN :return_code := stats.fetch_player_graph_3_years(:player_id, :start_year, :graph_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        player_id: parseInt(playerId),
        start_year: currentYear,
        graph_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_player_graph_3_years'
    )
    
    // 6. Fetch next opponent
    let nextOpponent = null
    let playerVsOpponent = []
    let positionVsOpponent = []
    
    try {
      const opponentResult = await executeProcedure(
        connection,
        `BEGIN stats.fetch_nfl_opponentid(:player_id, :opponent_cursor); END;`,
        {
          player_id: parseInt(playerId),
          opponent_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_nfl_opponentid'
      )
      
      if (opponentResult.outBinds.opponent_cursor && opponentResult.outBinds.opponent_cursor.length > 0) {
        nextOpponent = opponentResult.outBinds.opponent_cursor[0]
        const oppId = nextOpponent.TEAMID
        
        // 7. Fetch player vs opponent history
        const playerVsOppResult = await executeProcedure(
          connection,
          `BEGIN stats.fetch_player_history_versus(:player_id, :opp_id, :pvsopp_cursor); END;`,
          {
            player_id: parseInt(playerId),
            opp_id: oppId,
            pvsopp_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
          },
          'fetch_player_history_versus'
        )
        playerVsOpponent = playerVsOppResult.outBinds.pvsopp_cursor || []
        
        // 8. Fetch position vs opponent history
        if (player.POSITIONID) {
          const positionVsOppResult = await executeProcedure(
            connection,
            `BEGIN stats.fetch_position_history_versus(:position_id, :opp_id, :posvsopp_cursor); END;`,
            {
              position_id: player.POSITIONID,
              opp_id: oppId,
              posvsopp_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
            },
            'fetch_position_history_versus'
          )
          positionVsOpponent = positionVsOppResult.outBinds.posvsopp_cursor || []
        }
      }
    } catch (error) {
      console.warn('Could not fetch opponent data:', error.message)
    }
    
    
    
    // Map database columns to frontend format
    const playerDetail = {
      id: player.OID,
      firstName: player.FIRSTNAME,
      lastName: player.LASTNAME,
      name: `${player.FIRSTNAME} ${player.LASTNAME}`,
      fullName: player.PLAYER,
      position: player.POSITION,
      positionId: player.POSITIONID,
      nflTeam: nflTeamInfo?.TEAMABBREVIATION || player.REALTEAMABBREVIATION || player.NFLTEAMABBREVIATION || player.TEAMABBREVIATION || 'FA',
      nflTeamId: player.NFLTEAMID || player.REALTEAMID,
      fantasyTeam: currentSeasonData?.TEAMABBREV || player.TEAMABBREV || 'Free Agent',
      fantasyTeamName: fantasyTeamInfo?.TEAMNAME || currentSeasonData?.TEAMNAME || player.TEAMNAME || 
                       (currentSeasonData?.TEAMABBREV ? `Team ${currentSeasonData.TEAMABBREV}` : 'Free Agent'),
      byeWeek: nflTeamInfo?.BYEWEEK || player.BYEWEEK || null,
      jerseyNumber: player.JERSEYNUMBER,
      experience: player.EXPERIENCE,
      height: player.HEIGHT,
      weight: player.WEIGHT,
      college: player.COLLEGE,
      birthDate: player.BIRTHDATE,
      injuryStatus: player.INJURYSTATUS || 'Active',
      injury: player.INJURY,
      practiceStatus: player.PRACTICESTATUS,
      isOnIR: player.ISONINJUREDRESERVE === 1,
      isStarter: player.STARTER === 1,
      isProtected: player.PROTECTED === 1,
      weekOffPUP: player.WEEKOFFPUP,
      showBlocking: player.SHOWBLOCKING === 1,
      cbsId: player.CBSID,
      gsisId: player.GSISID,
      nflUrl: player.NFLURL,
      draftPosition: player.DRAFTPOSITION,
      draftRound: player.DRAFTROUND,
      draftYear: player.DRAFTYEAR,
      // Statistics (prefer current season data)
      currentSeason: player.SEASON,
      games: currentSeasonData?.GAMES || player.GAMES || 0,
      averagePoints: currentSeasonData?.AVERAGEPOINTS ? parseFloat(currentSeasonData.AVERAGEPOINTS).toFixed(1) : 
                     (player.AVERAGEPOINTS ? parseFloat(player.AVERAGEPOINTS).toFixed(1) : '0.0'),
      totalPoints: currentSeasonData?.TOTALPOINTS ? parseFloat(currentSeasonData.TOTALPOINTS).toFixed(1) : 
                   (player.TOTALPOINTS ? parseFloat(player.TOTALPOINTS).toFixed(1) : '0.0'),
      stddev: currentSeasonData?.STDDEV ? parseFloat(currentSeasonData.STDDEV).toFixed(1) : 
              (player.STDDEV ? parseFloat(player.STDDEV).toFixed(1) : '0.0'),
      lastScore: currentSeasonData?.LASTSCORE || player.LASTSCORE || 0,
      
      // Additional data from other queries
      history: historyResult.outBinds.history_cursor || [],
      careerStats: statsResult.outBinds.stats_cursor || [],
      gameLog: gamelogResult.outBinds.gamelog_cursor || [],
      performances: graphResult.outBinds.graph_cursor || [],
      nextOpponent: nextOpponent ? nextOpponent.TEAMABBREV : null,
      playerVsOpponent: playerVsOpponent,
      positionVsOpponent: positionVsOpponent
    }
    
    return {
      success: true,
      data: playerDetail
    }
    
  } catch (error) {
    console.error('players/detail/[id].js: Error fetching player details:', error)
    
    if (error.statusCode) {
      throw error
    }
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch player details',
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