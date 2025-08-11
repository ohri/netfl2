import { executeQuery } from '../utils/database.js'
import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    console.log('teams.js: Attempting to call team.fetch_teams...')
    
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
    console.log('teams.js: Connection acquired')
    
    // Execute with timeout to prevent hanging
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 10 seconds')), 10000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN :return_code := team.fetch_teams(:teams_cursor); END;`,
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
    console.log('teams.js: PL/SQL executed, return code:', result.outBinds.return_code)
    
    // Process cursor immediately
    const cursor = result.outBinds.teams_cursor
    console.log('teams.js: Cursor type:', typeof cursor)
    console.log('teams.js: Cursor has getRows:', typeof cursor?.getRows)
    
    if (cursor && typeof cursor.getRows === 'function') {
      console.log('teams.js: About to call getRows...')
      const rows = await cursor.getRows(100) // Smaller batch size
      console.log('teams.js: getRows returned', rows.length, 'rows')
      
      await cursor.close()
      console.log('teams.js: Cursor closed')
      
      // Map database columns to frontend format
      const mappedData = rows.map(team => ({
        id: team.TEAMID,
        name: team.TEAMNAME,
        abbreviation: team.TEAMABBREV,
        city: team.NEARESTCITY,
        stadium: team.STADIUM,
        division: team.DIVISIONID
      }))
      
      return {
        success: true,
        data: mappedData
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('teams.js: Error:', error)
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch teams',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('teams.js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('teams.js: Error closing connection:', error)
      }
    }
  }
})