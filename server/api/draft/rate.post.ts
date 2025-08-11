import oracledb from 'oracledb'

async function executeProcedure(connection, sql, binds, name) {
  const timeoutPromise = new Promise((_, reject) => 
    setTimeout(() => reject(new Error(`${name} timeout after 15 seconds`)), 15000)
  )
  
  const queryPromise = connection.execute(sql, binds, { 
    outFormat: oracledb.OUT_FORMAT_OBJECT,
    autoCommit: true
  })
  
  const result = await Promise.race([queryPromise, timeoutPromise])
  
  return result
}

export default defineEventHandler(async (event) => {
  let connection
  
  try {
    // Parse request body
    const body = await readBody(event)
    const { pickId, rating, userId } = body
    
    // Validate input
    if (!pickId || !rating || !userId) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Missing required fields: pickId, rating, userId'
      })
    }
    
    if (rating < 1 || rating > 5) {
      throw createError({
        statusCode: 400,
        statusMessage: 'Rating must be between 1 and 5'
      })
    }
    
    console.log('draft/rate.post.ts: Submitting rating for pick:', pickId, 'rating:', rating, 'user:', userId)
    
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
    
    // Submit the rating using the draft package
    const result = await executeProcedure(
      connection,
      `BEGIN :return_code := draft.rate_pick(:pick_id, :user_id, :rating_value); END;`,
      {
        return_code: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        pick_id: pickId,
        user_id: userId,
        rating_value: rating
      },
      'rate_pick'
    )
    
    const returnCode = result.outBinds.return_code
    
    if (returnCode === 1) {
      return {
        success: true,
        message: 'Rating submitted successfully'
      }
    } else if (returnCode === -1) {
      throw createError({
        statusCode: 403,
        statusMessage: 'You cannot rate your own pick'
      })
    } else if (returnCode === -2) {
      throw createError({
        statusCode: 404,
        statusMessage: 'Pick not found'
      })
    } else {
      throw createError({
        statusCode: 500,
        statusMessage: 'Failed to submit rating'
      })
    }
    
  } catch (error) {
    console.error('draft/rate.post.ts: Error submitting rating:', error)
    
    if (error.statusCode) {
      throw error
    }
    
    throw createError({
      statusCode: 500,
      statusMessage: 'Failed to submit rating',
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