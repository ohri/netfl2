import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    console.log('nfl-teams: Attempting to call team.fetch_real_teams_clean...')
    
    // Get connection directly like the working version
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
    console.log('nfl-teams: Connection acquired')
    
    // Execute with timeout to prevent hanging
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 10 seconds')), 10000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN :return_code := team.fetch_real_teams_clean(:teams_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        teams_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    console.log('nfl-teams: PL/SQL executed, return code:', result.outBinds.return_code)
    
    // Process cursor immediately
    const cursor = result.outBinds.teams_cursor
    console.log('nfl-teams: Cursor type:', typeof cursor)
    
    if (cursor && typeof cursor.getRows === 'function') {
      console.log('nfl-teams: About to call getRows...')
      const rows = await cursor.getRows(100)
      console.log('nfl-teams: getRows returned', rows.length, 'rows')
      
      await cursor.close()
      console.log('nfl-teams: Cursor closed')
      
      return {
        success: true,
        data: rows
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('nfl-teams: Error:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch NFL teams',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('nfl-teams: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('nfl-teams: Error closing connection:', error)
      }
    }
  }
})