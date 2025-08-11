import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const playerId = getRouterParam(event, 'id')
    const query = getQuery(event)
    const season = query.season || null // Optional season parameter
    
    if (!playerId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Player ID is required'
      })
    }
    
    console.log('players/[id]/stats.js: Fetching player stats for ID:', playerId, 'Season:', season)
    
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
    console.log('players/[id]/stats.js: Connection acquired')
    
    // Execute with timeout to prevent hanging
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 15 seconds')), 15000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN :return_code := player.fetch_detailed_player_stats(:player_id, :season, :stats_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        player_id: { val: parseInt(playerId), type: oracledb.NUMBER, dir: oracledb.BIND_IN },
        season: { val: season ? parseInt(season) : null, type: oracledb.NUMBER, dir: oracledb.BIND_IN },
        stats_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    console.log('players/[id]/stats.js: PL/SQL executed, return code:', result.outBinds.return_code)
    
    // Process the cursor
    const cursor = result.outBinds.stats_cursor
    console.log('players/[id]/stats.js: Cursor type:', typeof cursor)
    
    if (cursor && typeof cursor.getRows === 'function') {
      console.log('players/[id]/stats.js: About to call getRows...')
      const rows = await cursor.getRows(100) // Get up to 100 weeks of stats
      console.log('players/[id]/stats.js: getRows returned', rows.length, 'rows')
      
      await cursor.close()
      console.log('players/[id]/stats.js: Cursor closed')
      
      // Map database columns to frontend format
      const stats = rows.map(stat => ({
        week: stat.WEEK,
        season: stat.SEASON,
        playerScore: stat.PLAYERSCORE ? parseFloat(stat.PLAYERSCORE).toFixed(1) : '0.0',
        blockingPoints: stat.BLOCKINGPOINTS ? parseFloat(stat.BLOCKINGPOINTS).toFixed(1) : '0.0',
        totalScore: stat.TOTALSCORE ? parseFloat(stat.TOTALSCORE).toFixed(1) : '0.0',
        averagePoints: stat.AVERAGEPOINTS ? parseFloat(stat.AVERAGEPOINTS).toFixed(1) : '0.0',
        opponent: stat.OPPONENT,
        gameStatus: stat.GAMESTATUS,
        weekId: stat.WEEKID
      }))
      
      return {
        success: true,
        data: stats,
        playerId: parseInt(playerId),
        season: season
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('players/[id]/stats.js: Error fetching player stats:', error)
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch player statistics',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('players/[id]/stats.js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('players/[id]/stats.js: Error closing connection:', error)
      }
    }
  }
})