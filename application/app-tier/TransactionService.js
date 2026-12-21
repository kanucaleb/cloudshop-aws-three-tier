const mysql = require("mysql2/promise");
const { getDatabaseCredentials } = require("./SecretsConfig");

let pool;
let refreshPromise = null;

const activeConnections = new Map();
const retiredPools = new Set();

async function createDatabasePool() {
  const credentials = await getDatabaseCredentials();

  const host = process.env.DB_HOST;
  const database = process.env.DB_NAME;

  if (!host || !database) {
    throw new Error("DB_HOST and DB_NAME must be configured");
  }

  return mysql.createPool({
    host,
    user: credentials.username,
    password: credentials.password,
    database,
    port: 3306,
    // Allow time for Aurora Serverless v2 to resume
    connectTimeout: 30000,
    // Connection pool configuration
    waitForConnections: true,
    connectionLimit: 10,
    maxIdle: 0,
    idleTimeout: 60000,
    enableKeepAlive: false,

    // TLS encryption
    ssl: {
      ca: require("fs").readFileSync(
        process.env.DB_CA_CERT_PATH || "/etc/cloudshop/global-bundle.pem",
      ),
      rejectUnauthorized: true,
    },
  });
}

async function initializeDatabase() {
  pool = await createDatabasePool();

  const connection = await pool.getConnection();

  try {
    await connection.query("SELECT 1");

    console.log("Aurora MySQL connection established");

    // Verify that the required database table is accessible.
    await connection.query(`
      SELECT id, amount, description, created_at
      FROM transactions
      LIMIT 0
    `);

    console.log("Transactions table verified successfully");
  } finally {
    connection.release();
  }
}
function getPool() {
  if (!pool) {
    throw new Error("Database has not been initialized");
  }

  return pool;
}
function trackConnection(targetPool) {
  const count = activeConnections.get(targetPool) || 0;

  activeConnections.set(targetPool, count + 1);
}

function untrackConnection(targetPool) {
  const count = activeConnections.get(targetPool) || 0;

  if (count <= 1) {
    activeConnections.delete(targetPool);
    closeRetiredPool(targetPool);
  } else {
    activeConnections.set(targetPool, count - 1);
  }
}

function closeRetiredPool(targetPool) {
  if (retiredPools.has(targetPool) && !activeConnections.has(targetPool)) {
    retiredPools.delete(targetPool);

    targetPool.end().catch(() => {
      console.warn("Failed to close retired database pool");
    });
  }
}
async function refreshDatabasePool(failedPool) {
  if (refreshPromise) {
    return refreshPromise;
  }

  if (pool !== failedPool) {
    return pool;
  }

  refreshPromise = (async () => {
    console.warn("Refreshing database credentials");

    const newPool = await createDatabasePool();

    try {
      const connection = await newPool.getConnection();
      connection.release();
    } catch (error) {
      try {
        await newPool.end();
      } catch (cleanupError) {
        console.warn("Failed to close unsuccessful database pool");
      }

      throw error;
    }

    const oldPool = pool;
    pool = newPool;

    console.log("Database credentials refreshed successfully");

    retiredPools.add(oldPool);
    closeRetiredPool(oldPool);

    return pool;
  })();

  try {
    return await refreshPromise;
  } finally {
    refreshPromise = null;
  }
}
async function acquireTrackedConnection(targetPool) {
  trackConnection(targetPool);

  try {
    const connection = await targetPool.getConnection();

    let released = false;

    return {
      connection,
      release: () => {
        if (released) {
          return;
        }

        released = true;

        try {
          connection.release();
        } finally {
          untrackConnection(targetPool);
        }
      },
    };
  } catch (error) {
    untrackConnection(targetPool);
    throw error;
  }
}
async function getDatabaseConnection() {
  if (refreshPromise) {
    await refreshPromise;
  }

  const currentPool = getPool();

  try {
    return await acquireTrackedConnection(currentPool);
  } catch (error) {
    if (error.code !== "ER_ACCESS_DENIED_ERROR") {
      throw error;
    }

    console.warn(
      "Database authentication failed. Attempting credential refresh",
    );

    await refreshDatabasePool(currentPool);

    return await acquireTrackedConnection(getPool());
  }
}
async function executeQuery(sql, params = []) {
  const { connection, release } = await getDatabaseConnection();

  try {
    return await connection.execute(sql, params);
  } finally {
    release();
  }
}
async function addTransaction(amount, description) {
  const [result] = await executeQuery(
    "INSERT INTO transactions (amount, description) VALUES (?, ?)",
    [amount, description],
  );

  return result.insertId;
}

async function getAllTransactions() {
  const [rows] = await executeQuery(
    "SELECT id, amount, description FROM transactions ORDER BY id DESC",
  );

  return rows;
}

async function findTransactionById(id) {
  const [rows] = await executeQuery(
    "SELECT id, amount, description FROM transactions WHERE id = ?",
    [id],
  );

  return rows[0] || null;
}

async function deleteTransactionById(id) {
  const [result] = await executeQuery("DELETE FROM transactions WHERE id = ?", [
    id,
  ]);

  return result.affectedRows;
}

async function deleteAllTransactions() {
  const [result] = await executeQuery("DELETE FROM transactions");

  return result.affectedRows;
}

module.exports = {
  initializeDatabase,
  addTransaction,
  getAllTransactions,
  findTransactionById,
  deleteTransactionById,
  deleteAllTransactions,
};
