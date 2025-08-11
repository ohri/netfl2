import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  const teamId = getRouterParam(event, 'id')
  let connection
  
  if (!teamId) {
    throw createError({
      statusCode: 400,
      statusMessage: 'Team ID is required'
    })
  }

  try {
    console.log('nfl-teams/[id]/roster: Attempting to call player.fetch_players_byrealteam...')
    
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
    
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 10 seconds')), 10000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN player.fetch_players_byrealteam(:teamId, :players_cursor); END;`,
      {
        teamId: parseInt(teamId),
        players_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    const cursor = result.outBinds.players_cursor
    
    if (cursor && typeof cursor.getRows === 'function') {
      const rows = await cursor.getRows(1000)
      await cursor.close()
      
      return {
        success: true,
        data: rows
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('Error fetching NFL team roster:', error)
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch NFL team roster'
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