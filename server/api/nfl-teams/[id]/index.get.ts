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
    console.log('nfl-teams/[id]: Attempting to call team.fetch_nflteam...')
    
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
      `BEGIN team.fetch_nflteam(:teamId, :team_cursor); END;`,
      {
        teamId: parseInt(teamId),
        team_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    const cursor = result.outBinds.team_cursor
    
    if (cursor && typeof cursor.getRows === 'function') {
      const rows = await cursor.getRows(100)
      await cursor.close()
      
      if (rows.length === 0) {
        throw createError({
          statusCode: 404,
          statusMessage: 'Team not found'
        })
      }

      return {
        success: true,
        data: rows[0]
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('Error fetching NFL team:', error)
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch NFL team'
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