import oracledb from 'oracledb'

// Set oracledb defaults BEFORE creating the pool
oracledb.autoCommit = false;  // Critical for cursors
oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
oracledb.fetchAsString = [oracledb.DATE, oracledb.CLOB];

// Database connection configuration
const dbConfig = {
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  connectString: process.env.DB_CONNECT_STRING,
  poolMin: 2,
  poolMax: 10,
  poolIncrement: 1,
  poolTimeout: 60,
  queueTimeout: 60000,
  // Important for cursors
  stmtCacheSize: 30,
  poolPingInterval: 60,
  events: false,
  externalAuth: false,
  homogeneous: true,
  // Add session callback to ensure proper session state
  sessionCallback: async function(connection, requestedTag) {
    // Set session properties that help with cursor handling
    await connection.execute(`ALTER SESSION SET CURSOR_SHARING = EXACT`);
    // Ensure autocommit is off at session level too
    connection.autoCommit = false;
  }
}

let pool = null

// Initialize connection pool
export async function initializeDatabase() {
  try {
    if (!pool) {
      pool = await oracledb.createPool(dbConfig)
      console.log('Database connection pool created successfully')
    }
    return pool
  } catch (error) {
    console.error('Database connection error:', error)
    throw error
  }
}

// Execute a database query
export async function executeQuery(sql, binds = [], options = {}) {
  let connection
  
  try {
    if (!pool) {
      await initializeDatabase()
    }
    
    connection = await pool.getConnection()
    
    const result = await connection.execute(sql, binds, {
      outFormat: oracledb.OUT_FORMAT_OBJECT,
      ...options
    })
    
    return result
  } catch (error) {
    console.error('Database query error:', error)
    throw error
  } finally {
    if (connection) {
      try {
        await connection.close()
      } catch (error) {
        console.error('Error closing connection:', error)
      }
    }
  }
}

// First, let's update executeQueryWithCursor with better logging
export async function executeQueryWithCursor(sql, binds = [], options = {}) {
  let connection;
  
  try {
    console.log('executeQueryWithCursor: Getting connection...');
    if (!pool) {
      await initializeDatabase();
    }
    
    connection = await pool.getConnection();
    console.log('executeQueryWithCursor: Connection acquired');
    
    console.log('executeQueryWithCursor: Executing SQL:', sql);
    const result = await connection.execute(
      sql,
      binds,
      {
        outFormat: oracledb.OUT_FORMAT_OBJECT,
        autoCommit: false,
        ...options
      }
    );
    console.log('executeQueryWithCursor: SQL executed successfully');
    
    // Process OUT binds containing cursors
    if (result.outBinds) {
      console.log('executeQueryWithCursor: Processing outBinds:', Object.keys(result.outBinds));
      
      for (const [key, value] of Object.entries(result.outBinds)) {
        console.log(`executeQueryWithCursor: Checking ${key}, type:`, typeof value);
        
        // Check if it's a ResultSet (cursor)
        if (value && typeof value.getRows === 'function') {
          try {
            console.log(`executeQueryWithCursor: ${key} is a cursor, fetching rows...`);
            const rows = await value.getRows(10000); // This might be where it hangs
            console.log(`executeQueryWithCursor: Fetched ${rows.length} rows from ${key}`);
            
            await value.close();
            console.log(`executeQueryWithCursor: Cursor ${key} closed`);
            
            result.outBinds[key] = rows;
          } catch (error) {
            console.error(`executeQueryWithCursor: Error processing cursor ${key}:`, error);
            result.outBinds[key] = [];
          }
        }
      }
    }
    
    console.log('executeQueryWithCursor: Returning result');
    return result;
    
  } catch (error) {
    console.error('executeQueryWithCursor: Error:', error);
    throw error;
  } finally {
    if (connection) {
      try {
        console.log('executeQueryWithCursor: Closing connection');
        await connection.close();
      } catch (error) {
        console.error('executeQueryWithCursor: Error closing connection:', error);
      }
    }
  }
}

// Call a stored procedure/function
export async function callProcedure(procedureName, binds = [], options = {}) {
  const sql = `BEGIN ${procedureName}; END;`
  return await executeQuery(sql, binds, options)
}

// Call a function that returns a cursor
export async function callFunction(functionName, binds = [], options = {}) {
  const sql = `SELECT * FROM TABLE(${functionName})`
  return await executeQuery(sql, binds, options)
}

// Close the connection pool
export async function closeDatabase() {
  if (pool) {
    try {
      await pool.close()
      pool = null
      console.log('Database connection pool closed')
    } catch (error) {
      console.error('Error closing database pool:', error)
    }
  }
}