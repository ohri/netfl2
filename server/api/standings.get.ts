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

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    console.log('standings.get.ts: Fetching standings data...')
    
    // Get season from query parameter
    const query = getQuery(event)
    const season = query.season ? parseInt(query.season) : null
    
    console.log('Fetching standings for season:', season || 'current')
    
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
    
    // 1. Get standings data
    let standingsResult
    if (season) {
      standingsResult = await executeProcedure(
        connection,
        `BEGIN :return_code := schedule.fetch_standings(:season, :standings_cursor); END;`,
        {
          return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
          season: season,
          standings_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_standings'
      )
    } else {
      standingsResult = await executeProcedure(
        connection,
        `BEGIN :return_code := schedule.fetch_current_standings(:standings_cursor); END;`,
        {
          return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
          standings_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_current_standings'
      )
    }
    
    const standings = standingsResult.outBinds.standings_cursor || []
    console.log(`Fetched ${standings.length} teams for standings`)
    
    // 2. Get power rankings data
    let powerRankingsResult
    if (season) {
      powerRankingsResult = await executeProcedure(
        connection,
        `BEGIN :return_code := schedule.fetch_power_rankings(:season, :rankings_cursor); END;`,
        {
          return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
          season: season,
          rankings_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_power_rankings'
      )
    } else {
      powerRankingsResult = await executeProcedure(
        connection,
        `BEGIN :return_code := schedule.fetch_current_power_rankings(:rankings_cursor); END;`,
        {
          return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
          rankings_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
        },
        'fetch_current_power_rankings'
      )
    }
    
    const powerRankings = powerRankingsResult.outBinds.rankings_cursor || []
    console.log(`Fetched ${powerRankings.length} teams for power rankings`)
    
    // 3. Process standings data by conference and division
    const standingsByConference = {}
    standings.forEach(team => {
      const conference = team.CONFERENCENAME
      const division = team.DIVISIONNAME
      
      if (!standingsByConference[conference]) {
        standingsByConference[conference] = {}
      }
      
      if (!standingsByConference[conference][division]) {
        standingsByConference[conference][division] = []
      }
      
      standingsByConference[conference][division].push({
        teamId: team.TEAMID,
        teamName: team.TEAMNAME,
        teamAbbrev: team.TEAMABBREV,
        conference: team.CONFERENCENAME,
        division: team.DIVISIONNAME,
        wins: team.WINS || 0,
        losses: team.LOSSES || 0,
        ties: team.TIES || 0,
        winPercentage: team.WINS ? ((team.WINS / (team.WINS + team.LOSSES + (team.TIES || 0))) * 100).toFixed(1) : '0.0'
      })
    })
    
    // 4. Process power rankings data
    const processedPowerRankings = powerRankings.map((team, index) => ({
      rank: index + 1,
      teamId: team.TEAMID,
      teamName: team.TEAMNAME,
      teamAbbrev: team.TEAMABBREV,
      averageOffense: parseFloat(team.AVERAGEOFFENSE || 0).toFixed(2),
      averageDefense: parseFloat(team.AVERAGEDEFENSE || 0).toFixed(2),
      averageTotal: parseFloat(team.AVERAGETOTAL || 0).toFixed(2),
      lastAverage: parseFloat(team.LASTAVERAGE || 0).toFixed(2),
      change: (parseFloat(team.AVERAGETOTAL || 0) - parseFloat(team.LASTAVERAGE || 0)).toFixed(2),
      sosRecord: team.SOS || 'N/A',
      sosPoints: team.SOS_POINTS || 'N/A'
    }))
    
    // Find highest values for highlighting
    let highestOffense = { value: 0, teamAbbrev: null }
    let highestDefense = { value: 0, teamAbbrev: null }
    let highestTotal = { value: 0, teamAbbrev: null }
    
    processedPowerRankings.forEach(team => {
      const offense = parseFloat(team.averageOffense)
      const defense = parseFloat(team.averageDefense)
      const total = parseFloat(team.averageTotal)
      
      if (offense > highestOffense.value) {
        highestOffense = { value: offense, teamAbbrev: team.teamAbbrev }
      }
      if (defense > highestDefense.value) {
        highestDefense = { value: defense, teamAbbrev: team.teamAbbrev }
      }
      if (total > highestTotal.value) {
        highestTotal = { value: total, teamAbbrev: team.teamAbbrev }
      }
    })
    
    // Add highlighting info to power rankings
    processedPowerRankings.forEach(team => {
      team.isHighestOffense = team.teamAbbrev === highestOffense.teamAbbrev
      team.isHighestDefense = team.teamAbbrev === highestDefense.teamAbbrev
      team.isHighestTotal = team.teamAbbrev === highestTotal.teamAbbrev
    })
    
    // 5. Get season info for display
    const displaySeason = season || new Date().getFullYear()
    
    return {
      success: true,
      data: {
        season: displaySeason,
        standings: standingsByConference,
        powerRankings: processedPowerRankings,
        highlights: {
          highestOffense,
          highestDefense,
          highestTotal
        }
      }
    }
    
  } catch (error) {
    console.error('standings.get.ts: Error fetching standings:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch standings',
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