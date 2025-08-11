// Create a test file to run directly (test-cursor.js)
import oracledb from 'oracledb';

async function testCursor() {
  let connection;
  
  try {
    // Set autoCommit to false globally
    oracledb.autoCommit = false;
    oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
    
    // Direct connection (no pool)
    connection = await oracledb.getConnection({
      user: 'netfl',
      password: 'f00tb411',
      connectString: 'netfl.org:1521/ulmo'
    });
    
    console.log('Connected. AutoCommit:', connection.autoCommit);
    
    // Test 1: Simple cursor test
    console.log('\n--- Test 1: Simple cursor ---');
    const result1 = await connection.execute(
      `BEGIN 
         OPEN :cursor FOR SELECT 1 as id, 'Test' as name FROM dual;
       END;`,
      {
        cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      }
    );
    
    console.log('Result1 outBinds:', Object.keys(result1.outBinds));
    console.log('Cursor type:', result1.outBinds.cursor?.constructor.name);
    
    if (result1.outBinds.cursor) {
      const rows = await result1.outBinds.cursor.getRows();
      console.log('Rows from test cursor:', rows);
      await result1.outBinds.cursor.close();
    }
    
    // Test 2: Your actual procedure
    console.log('\n--- Test 2: team.fetch_teams ---');
    let retval = -1;
    const result2 = await connection.execute(
      `BEGIN :retval := team.fetch_teams(:teams_cursor); END;`,
      {
        retval: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
        teams_cursor: { type: oracledb.CURSOR, dir: oracledb.BIND_OUT }
      },
      { autoCommit: false }
    );
    
    console.log('Result2 outBinds:', Object.keys(result2.outBinds));
    console.log('Cursor type:', result2.outBinds.teams_cursor?.constructor.name);
    console.log('Cursor object:', result2.outBinds.teams_cursor);
    
    if (result2.outBinds.teams_cursor) {
      try {
        const rows = await result2.outBinds.teams_cursor.getRows(10);
        console.log('First 10 rows:', rows);
        await result2.outBinds.teams_cursor.close();
      } catch (e) {
        console.error('Error fetching from cursor:', e.message);
      }
    }
    
  } catch (error) {
    console.error('Test error:', error);
  } finally {
    if (connection) {
      await connection.close();
    }
  }
}

// Run the test
testCursor().then(() => {
  console.log('\nTest complete');
  process.exit(0);
}).catch(err => {
  console.error('Fatal error:', err);
  process.exit(1);
});