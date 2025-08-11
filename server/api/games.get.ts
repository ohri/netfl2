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
        const rows = await cursor.getRows(100)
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
    console.log('games.get.ts: Fetching games list...')
    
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
    
    // Get year from query or use 2024 (since 2025 might not have games yet)
    const query = getQuery(event)
    const currentYear = query.year ? parseInt(query.year) : 2024
    
    // Fetch games for current season (limit to recent games)
    const gamesResult = await executeProcedure(
      connection,
      `BEGIN :return_code := schedule.fetch_games_byseason(:season, :games_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        season: currentYear,
        games_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      'fetch_games_byseason'
    )
    
    const games = gamesResult.outBinds.games_cursor || []
    
    // Debug: log the first game structure
    if (games.length > 0) {
      console.log('First game fields:', Object.keys(games[0]))
      console.log('First game data:', games[0])
    }
    
    // Format games data - try different field names
    const formattedGames = games.map(game => ({
      gameId: game.OID || game.GAMEID || game.ID,
      week: game.WEEK || game.WEEKNUMBER,
      season: game.SEASON,
      homeTeam: game.HOMETEAM || game.HOME,
      awayTeam: game.VISITINGTEAM || game.VISITOR || game.AWAY,
      gameDate: game.GAMEDATE,
      gameTime: game.GAMETIME
    }))
    
    return {
      success: true,
      data: formattedGames.slice(0, 20) // Limit to first 20 games
    }
    
  } catch (error) {
    console.error('games.get.ts: Error fetching games:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch games',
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