import oracledb from 'oracledb'

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    const teamId = getRouterParam(event, 'teamId')
    
    if (!teamId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Team ID is required'
      })
    }
    
    console.log('players/[teamId].js: Fetching players for team ID:', teamId)
    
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
    console.log('players/[teamId].js: Connection acquired')
    
    // Execute with timeout to prevent hanging
    const timeoutPromise = new Promise((_, reject) => 
      setTimeout(() => reject(new Error('Query timeout after 15 seconds')), 15000)
    )
    
    const queryPromise = connection.execute(
      `BEGIN :return_code := player.fetch_players_byteam(:team_id, :players_cursor); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        team_id: { val: parseInt(teamId), type: oracledb.NUMBER, dir: oracledb.BIND_IN },
        players_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { 
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false
      }
    )
    
    const result = await Promise.race([queryPromise, timeoutPromise])
    console.log('players/[teamId].js: PL/SQL executed, return code:', result.outBinds.return_code)
    
    // Process the cursor
    const cursor = result.outBinds.players_cursor
    console.log('players/[teamId].js: Cursor type:', typeof cursor)
    
    if (cursor && typeof cursor.getRows === 'function') {
      console.log('players/[teamId].js: About to call getRows...')
      const rows = await cursor.getRows(1000) // Fetch up to 1000 rows for large rosters
      console.log('players/[teamId].js: getRows returned', rows.length, 'rows')
      
      await cursor.close()
      console.log('players/[teamId].js: Cursor closed')
      
      // Map database columns to frontend format for roster page
      const players = rows.map(player => ({
        id: player.OID,
        name: `${player.FIRSTNAME} ${player.LASTNAME}`,
        firstName: player.FIRSTNAME,
        lastName: player.LASTNAME,
        position: player.POSITION,
        team: player.TEAMABBREVIATION || 'FA', // NFL Team
        byeWeek: player.BYEWEEK || '',
        netppg: player.AVERAGEPOINTS ? parseFloat(player.AVERAGEPOINTS).toFixed(1) : '0.0',
        stdev: player.STDDEV ? parseFloat(player.STDDEV).toFixed(1) : '0.0',
        status: player.INJURYSTATUS || 'Active',
        rosterStatus: player.ISONINJUREDRESERVE === 1 ? 'ir' : 
                     (player.STARTER === 1 ? 'starting' : 'bench'),
        isStarter: player.STARTER === 1,
        isOnIR: player.ISONINJUREDRESERVE === 1,
        isProtected: player.PROTECTED === 1,
        lastScore: player.LASTSCORE,
        injury: player.INJURY,
        practiceStatus: player.PRACTICESTATUS,
        games: player.GAMES || 0
      }))
      
      return {
        success: true,
        data: players
      }
    } else {
      throw new Error('Invalid cursor returned')
    }
    
  } catch (error) {
    console.error('players/[teamId].js: Error fetching players:', error)
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to fetch players',
      data: { error: error.message }
    })
  } finally {
    if (connection) {
      try {
        console.log('players/[teamId].js: Closing connection')
        await connection.close()
      } catch (error) {
        console.error('players/[teamId].js: Error closing connection:', error)
      }
    }
  }
})