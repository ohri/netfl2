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
        const rows = await cursor.getRows(10000)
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
    console.log('draft/index.get.ts: Fetching draft data...')
    
    // Get year from query parameter, default to current year
    const query = getQuery(event)
    const requestedYear = query.year ? parseInt(query.year) : new Date().getFullYear()
    
    console.log('Fetching draft data for year:', requestedYear)
    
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
    
    const currentYear = requestedYear
    
    // 1. Get draft status
    const draftStatusResult = await executeProcedure(
      connection,
      `BEGIN :draft_status := draft.get_draft_status(); END;`,
      {
        draft_status: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
      },
      'get_draft_status'
    )
    
    const isDraftOpen = draftStatusResult.outBinds.draft_status === 1
    
    // 2. Get all draft picks for the current season
    const picksResult = await executeProcedure(
      connection,
      `BEGIN :return_code := draft.fetch_all_picks(:season, :picks_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        season: currentYear,
        picks_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_all_picks'
    )
    
    const allPicks = picksResult.outBinds.picks_cursor || []
    
    // 3. Get all teams for mapping
    const teamsResult = await executeProcedure(
      connection,
      `BEGIN :return_code := team.fetch_teams(:teams_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        teams_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_teams'
    )
    
    const allTeams = teamsResult.outBinds.teams_cursor || []
    
    // Create team lookup map
    const teamMap = {}
    allTeams.forEach(team => {
      teamMap[team.TEAMID] = {
        id: team.TEAMID,
        name: team.TEAMNAME,
        abbreviation: team.TEAMABBREV,
        city: team.NEARESTCITY
      }
    })
    
    // Process picks data
    const processedPicks = allPicks.map(pick => {
      const originalTeam = teamMap[pick.ORIGINALTEAMID] || { id: pick.ORIGINALTEAMID, name: 'Unknown', abbreviation: 'UNK' }
      const currentTeam = teamMap[pick.OWNINGTEAMID] || { id: pick.OWNINGTEAMID, name: 'Unknown', abbreviation: 'UNK' }
      const isTraded = pick.ORIGINALTEAMID !== pick.OWNINGTEAMID
      
      const pickInRound = pick.POSITION || 1
      const pickRound = pick.PICKROUND || 1
      const overallPick = ((pickRound - 1) * 16) + pickInRound
      
      return {
        pickId: pick.OID,
        pickNumber: overallPick,
        round: pickRound,
        pickInRound: pickInRound,
        originalOwner: {
          teamId: originalTeam.id,
          teamName: originalTeam.name,
          teamAbbrev: originalTeam.abbreviation,
          ownerName: 'Unknown' // Would need owner lookup
        },
        currentOwner: {
          teamId: currentTeam.id,
          teamName: currentTeam.name,
          teamAbbrev: currentTeam.abbreviation,
          ownerName: 'Unknown' // Would need owner lookup
        },
        traded: isTraded,
        selected: pick.PLAYERID != null,
        playerId: pick.PLAYERID,
        playerName: pick.PLAYER,
        dueTime: pick.PICKDUE,
        pickTime: pick.PICKDUE, // Would be actual pick time when selected
        rating: pick.PICKRATINGRAW ? parseFloat(pick.PICKRATINGRAW).toFixed(1) : null,
        description: pick.CACHEDDESCRIPTION
      }
    })
    
    // Find current pick (first unselected pick)
    const currentPick = processedPicks.find(pick => !pick.selected) || processedPicks[0]
    const currentRound = currentPick?.round || 1
    
    // Get rounds list
    const rounds = [...new Set(allPicks.map(pick => pick.PICKROUND))].sort((a, b) => a - b)
    
    return {
      success: true,
      data: {
        draftStatus: {
          year: currentYear,
          isDraftOpen,
          currentRound,
          currentPick: currentPick?.pickNumber || 1,
          currentPickInRound: currentPick?.pickInRound || 1,
          currentTeam: currentPick?.currentOwner.teamName || 'Unknown',
          currentTeamAbbrev: currentPick?.currentOwner.teamAbbrev || 'UNK'
        },
        picks: processedPicks,
        rounds: rounds.map(round => ({
          round,
          isCurrent: round === currentRound
        })),
        totalRounds: rounds.length
      }
    }
    
  } catch (error) {
    console.error('draft/index.get.ts: Error fetching draft data:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch draft data',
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