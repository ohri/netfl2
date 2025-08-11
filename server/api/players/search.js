import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const query = getQuery(event)
    const searchTerm = query.q || query.search
    
    if (!searchTerm || searchTerm.trim().length === 0) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Search term is required'
      })
    }
    
    console.log('players/search.js: Searching for players with term:', searchTerm)
    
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
    console.log('players/search.js: Connection acquired')
    
    // Execute with timeout to prevent hanging
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 15 seconds')), 15000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN :return_code := player.search_players(:search_term, :players_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        search_term: { val: searchTerm, type: oracledb.STRING, dir: oracledb.BIND_IN },
        players_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    console.log('players/search.js: PL/SQL executed, return code:', result.outBinds.return_code)
    
    // Process the cursor
    const cursor = result.outBinds.players_cursor
    console.log('players/search.js: Cursor type:', typeof cursor)
    
    if (cursor && typeof cursor.getRows === 'function') {
      console.log('players/search.js: About to call getRows...')
      const rows = await cursor.getRows(500) // Fetch up to 500 search results
      console.log('players/search.js: getRows returned', rows.length, 'rows')
      
      await cursor.close()
      console.log('players/search.js: Cursor closed')
      
      // Map database columns to frontend format
      const players = rows.map(player => ({
        id: player.OID,
        name: `${player.FIRSTNAME} ${player.LASTNAME}`,
        firstName: player.FIRSTNAME,
        lastName: player.LASTNAME,
        position: player.POSITION,
        nflTeam: player.TEAMABBREVIATION || 'FA',
        byeWeek: player.BYEWEEK || '',
        fantasyTeam: player.TEAMABBREV || 'Free Agent',
        netppg: player.AVERAGEPOINTS ? parseFloat(player.AVERAGEPOINTS).toFixed(1) : '0.0',
        stdev: player.STDDEV ? parseFloat(player.STDDEV).toFixed(1) : '0.0',
        status: player.INJURYSTATUS || 'Active',
        isOnIR: player.ISONINJUREDRESERVE === 1,
        games: player.GAMES || 0,
        season: player.SEASON
      }))
      
      return {
        success: true,
        data: players,
        searchTerm: searchTerm,
        count: players.length
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('players/search.js: Error searching players:', error)
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to search players',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('players/search.js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('players/search.js: Error closing connection:', error)
      }
    }
  }
})