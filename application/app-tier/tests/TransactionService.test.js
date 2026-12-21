
const { test } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

// Locate the actual application source code
const servicePath = path.join(
  __dirname,
  "../TransactionService.js"
);

const serviceSource = fs.readFileSync(
  servicePath,
  "utf8"
);

// Create an independent mock testing environment
function createTestEnvironment() {
  let currentPassword = "password-v1";
  let secretPassword = "password-v1";
  let passwordVersion = 1;
  let secretFetchCount = 0;

  const pools = [];
  const executedStatements = [];

  let queryCount = 0;
  let pendingQuery = null;
  let pendingAcquisition = null;
  let nextConnectionError = null;
  let nextQueryError = null;
  let nextPoolEndError = null;

  let nextTransactionId = 2;

  const transactions = [
    {
      id: 1,
      amount: "25.50",
      description: "Initial transaction"
    }
  ];

  // Create a controllable asynchronous operation
  function createPause() {
    let resume;
    let notifyStarted;

    const started = new Promise((resolve) => {
      notifyStarted = resolve;
    });

    const wait = new Promise((resolve) => {
      resume = resolve;
    });

    return {
      started,
      wait,
      resume,
      notifyStarted
    };
  }

  // Pause the next SQL execution
  function pauseNextQuery() {
    pendingQuery = createPause();
    return pendingQuery;
  }

  // Pause the next connection acquisition
  function pauseNextAcquisition() {
    pendingAcquisition = createPause();
    return pendingAcquisition;
  }

  // Create simulated database errors
  function createError(code, message) {
    const error = new Error(message);
    error.code = code;
    return error;
  }

  // Mock AWS Secrets Manager
  const mockSecretsConfig = {
    async getDatabaseCredentials() {
      secretFetchCount++;

      return {
        username: "cloudshopadmin",
        password: secretPassword
      };
    }
  };

  // Mock MySQL connection pools
  const mockMysql = {
    createPool(config) {
      const mockPool = {
        password: config.password,
        closed: false,
        endCount: 0,
        activeCount: 0,
        activeAtEnd: null,
        pendingCount: 0,
        pendingAtEnd: null,

        async getConnection() {
          if (mockPool.closed) {
            throw new Error("Pool is closed");
          }

          mockPool.pendingCount++;

          try {
            // Simulate a pending connection acquisition
            if (pendingAcquisition) {
              const paused = pendingAcquisition;
              pendingAcquisition = null;

              paused.notifyStarted();

              await paused.wait;
            }

            if (mockPool.closed) {
              throw new Error(
                "Pool closed during connection acquisition"
              );
            }

            // Simulate a connection failure
            if (nextConnectionError) {
              const error = nextConnectionError;
              nextConnectionError = null;
              throw error;
            }

            // Reject outdated database credentials
            if (mockPool.password !== currentPassword) {
              throw createError(
                "ER_ACCESS_DENIED_ERROR",
                "Access denied"
              );
            }

            mockPool.activeCount++;

            let released = false;

            return {
              async query(sql) {
                return [[{ result: 1 }], []];
              },

              async execute(sql, params = []) {
                queryCount++;

                executedStatements.push({
                  sql,
                  params: Array.from(params),
                  password: mockPool.password
                });

                // Simulate a long-running query
                if (pendingQuery) {
                  const paused = pendingQuery;
                  pendingQuery = null;

                  paused.notifyStarted();

                  await paused.wait;
                }

                if (mockPool.closed) {
                  throw new Error(
                    "Pool closed during active query"
                  );
                }

                // Simulate an SQL execution failure
                if (nextQueryError) {
                  const error = nextQueryError;
                  nextQueryError = null;
                  throw error;
                }

                const normalizedSql = sql
                  .trim()
                  .replace(/\s+/g, " ")
                  .toUpperCase();

                // Simulate INSERT
                if (normalizedSql.startsWith("INSERT")) {
                  const id = nextTransactionId++;

                  transactions.push({
                    id,
                    amount: Number(params[0]).toFixed(2),
                    description: params[1]
                  });

                  return [
                    {
                      insertId: id,
                      affectedRows: 1
                    },
                    []
                  ];
                }

                // Simulate SELECT by ID
                if (
                  normalizedSql.startsWith("SELECT") &&
                  normalizedSql.includes("WHERE ID = ?")
                ) {
                  const rows = transactions
                    .filter((row) => row.id === params[0])
                    .map((row) => ({ ...row }));

                  return [rows, []];
                }

                // Simulate SELECT all transactions
                if (normalizedSql.startsWith("SELECT")) {
                  const rows = transactions
                    .map((row) => ({ ...row }))
                    .sort((a, b) => b.id - a.id);

                  return [rows, []];
                }

                // Simulate DELETE by ID
                if (
                  normalizedSql.startsWith("DELETE") &&
                  normalizedSql.includes("WHERE ID = ?")
                ) {
                  const index = transactions.findIndex(
                    (row) => row.id === params[0]
                  );

                  if (index === -1) {
                    return [{ affectedRows: 0 }, []];
                  }

                  transactions.splice(index, 1);

                  return [{ affectedRows: 1 }, []];
                }

                // Simulate DELETE all transactions
                if (normalizedSql.startsWith("DELETE")) {
                  const affectedRows = transactions.length;

                  transactions.length = 0;

                  return [{ affectedRows }, []];
                }

                throw new Error(
                  `Unexpected SQL statement: ${sql}`
                );
              },

              release() {
                if (released) {
                  throw new Error(
                    "Connection released twice"
                  );
                }

                released = true;

                mockPool.activeCount--;
              }
            };
          } finally {
            mockPool.pendingCount--;
          }
        },

        async end() {
          mockPool.endCount++;

          mockPool.activeAtEnd = mockPool.activeCount;

          mockPool.pendingAtEnd = mockPool.pendingCount;

          // Simulate unsuccessful pool cleanup
          if (nextPoolEndError) {
            const error = nextPoolEndError;
            nextPoolEndError = null;
            throw error;
          }

          mockPool.closed = true;
        }
      };

      pools.push(mockPool);

      return mockPool;
    }
  };

  // Rotate the database password
  function rotatePassword({
    updateSecret = true
  } = {}) {
    passwordVersion++;

    currentPassword = `password-v${passwordVersion}`;

    if (updateSecret) {
      secretPassword = currentPassword;
    }
  }

  // Simulate Secrets Manager catching up with rotation
  function synchronizeSecret() {
    secretPassword = currentPassword;
  }

  // Inject a connection acquisition error
  function failNextConnection(code, message) {
    nextConnectionError = createError(code, message);
  }

  // Inject an SQL execution error
  function failNextQuery(code, message) {
    nextQueryError = createError(code, message);
  }

  // Inject a pool cleanup error
  function failNextPoolEnd(message) {
    nextPoolEndError = new Error(message);
  }

  return {
    mockSecretsConfig,
    mockMysql,
    rotatePassword,
    synchronizeSecret,
    pauseNextQuery,
    pauseNextAcquisition,
    failNextConnection,
    failNextQuery,
    failNextPoolEnd,
    pools,
    executedStatements,
    getSecretFetchCount: () => secretFetchCount,
    getQueryCount: () => queryCount
  };
}

// Load the actual application with mock dependencies
function loadTransactionService(environment) {
  const mockModule = {
    exports: {}
  };

  const context = {
    module: mockModule,
    exports: mockModule.exports,

    require(moduleName) {
      if (moduleName === "mysql2/promise") {
        return environment.mockMysql;
      }

      if (moduleName === "./SecretsConfig") {
        return environment.mockSecretsConfig;
      }

      if (moduleName === "fs") {
        return {
          readFileSync() {
            return Buffer.from("mock-ca-certificate");
          }
        };
      }

      throw new Error(
        `Unexpected module requested: ${moduleName}`
      );
    },

    process: {
      env: {
        DB_HOST: "mock-database-host",
        DB_NAME: "cloudshop",
        DB_CA_CERT_PATH: "mock-certificate.pem"
      }
    },

    console
  };

  vm.runInNewContext(serviceSource, context, {
    filename: servicePath
  });

  return mockModule.exports;
}

// Create and initialize a fresh service for each test
async function setupTest() {
  const environment = createTestEnvironment();

  const service = loadTransactionService(environment);

  await service.initializeDatabase();

  return {
    environment,
    service
  };
}

// Verify the initial transaction
function assertInitialTransaction(transactions) {
  assert.equal(transactions.length, 1);
  assert.equal(transactions[0].id, 1);
  assert.equal(transactions[0].amount, "25.50");
  assert.equal(
    transactions[0].description,
    "Initial transaction"
  );
}

// TEST 1: Normal database operations
test("Normal database operations use the initial connection pool", async () => {
  const { environment, service } = await setupTest();

  const transactions = await service.getAllTransactions();

  assertInitialTransaction(transactions);

  assert.equal(environment.getSecretFetchCount(), 1);
  assert.equal(environment.pools.length, 1);
  assert.equal(environment.getQueryCount(), 1);
  assert.equal(environment.pools[0].closed, false);
  assert.equal(environment.pools[0].activeCount, 0);
});

// TEST 2: Automatic credential refresh
test("Database credentials refresh automatically after password rotation", async () => {
  const { environment, service } = await setupTest();

  assert.equal(environment.pools[0].password, "password-v1");

  environment.rotatePassword();

  const transactions = await service.getAllTransactions();

  assertInitialTransaction(transactions);

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);

  assert.equal(environment.pools[0].closed, true);
  assert.equal(environment.pools[0].endCount, 1);

  assert.equal(environment.pools[1].password, "password-v2");
  assert.equal(environment.pools[1].closed, false);

  assert.equal(environment.getQueryCount(), 1);

  const subsequentTransactions =
    await service.getAllTransactions();

  assertInitialTransaction(subsequentTransactions);

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);
  assert.equal(environment.getQueryCount(), 2);
});

// TEST 3: Concurrent credential refresh
test("Concurrent requests share a single credential refresh", async () => {
  const { environment, service } = await setupTest();

  environment.rotatePassword();

  const requestCount = 20;

  const requests = Array.from(
    { length: requestCount },
    () => service.getAllTransactions()
  );

  const results = await Promise.all(requests);

  assert.equal(results.length, requestCount);

  for (const transactions of results) {
    assertInitialTransaction(transactions);
  }

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);

  assert.equal(environment.pools[0].closed, true);
  assert.equal(environment.pools[0].endCount, 1);

  assert.equal(environment.pools[1].password, "password-v2");
  assert.equal(environment.pools[1].closed, false);
  assert.equal(environment.pools[1].activeCount, 0);

  assert.equal(environment.getQueryCount(), requestCount);
});

// TEST 4: Graceful connection pool retirement
test("Retired pools remain open until active queries finish", { timeout: 5000 }, async () => {
  const { environment, service } = await setupTest();

  const originalPool = environment.pools[0];

  const pausedQuery = environment.pauseNextQuery();

  const existingRequest = service.getAllTransactions();

  try {
    await pausedQuery.started;

    assert.equal(originalPool.activeCount, 1);

    environment.rotatePassword();

    const newTransactions =
      await service.getAllTransactions();

    assertInitialTransaction(newTransactions);

    assert.equal(environment.pools.length, 2);
    assert.equal(environment.getSecretFetchCount(), 2);

    assert.equal(originalPool.closed, false);
    assert.equal(originalPool.endCount, 0);
    assert.equal(originalPool.activeCount, 1);

    assert.equal(environment.pools[1].closed, false);
  } finally {
    pausedQuery.resume();
    await existingRequest;
  }

  const existingTransactions = await existingRequest;

  assertInitialTransaction(existingTransactions);

  assert.equal(originalPool.activeCount, 0);
  assert.equal(originalPool.closed, true);
  assert.equal(originalPool.endCount, 1);
  assert.equal(originalPool.activeAtEnd, 0);

  assert.equal(environment.pools[1].closed, false);
  assert.equal(environment.pools[1].activeCount, 0);

  assert.equal(environment.getQueryCount(), 2);
});

// TEST 5: Failed credential refresh
test("Failed credential refresh closes the unsuccessful replacement pool", async () => {
  const { environment, service } = await setupTest();

  const originalPool = environment.pools[0];

  // Rotate the database password without updating the secret
  environment.rotatePassword({
    updateSecret: false
  });

  await assert.rejects(
    () => service.getAllTransactions(),
    {
      code: "ER_ACCESS_DENIED_ERROR"
    }
  );

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);

  // The original pool must not be replaced
  assert.equal(originalPool.closed, false);
  assert.equal(originalPool.endCount, 0);

  // The unsuccessful candidate must be closed
  assert.equal(environment.pools[1].closed, true);
  assert.equal(environment.pools[1].endCount, 1);
  assert.equal(environment.pools[1].activeCount, 0);

  // No transaction SQL should execute
  assert.equal(environment.getQueryCount(), 0);
});

// TEST 6: Non-authentication connection errors
test("Non-authentication errors do not trigger credential refresh", async () => {
  const { environment, service } = await setupTest();

  environment.failNextConnection(
    "ETIMEDOUT",
    "Simulated connection timeout"
  );

  await assert.rejects(
    () => service.getAllTransactions(),
    {
      code: "ETIMEDOUT"
    }
  );

  assert.equal(environment.getSecretFetchCount(), 1);
  assert.equal(environment.pools.length, 1);
  assert.equal(environment.pools[0].closed, false);
  assert.equal(environment.pools[0].activeCount, 0);
  assert.equal(environment.getQueryCount(), 0);

  // Verify the service still handles subsequent requests
  const transactions = await service.getAllTransactions();

  assertInitialTransaction(transactions);

  assert.equal(environment.getSecretFetchCount(), 1);
  assert.equal(environment.getQueryCount(), 1);
});

// TEST 7: Duplicate INSERT prevention
test("Credential refresh does not execute an INSERT more than once", async () => {
  const { environment, service } = await setupTest();

  environment.rotatePassword();

  const transactionId = await service.addTransaction(
    50.75,
    "Credential rotation test"
  );

  assert.equal(transactionId, 2);

  const inserts = environment.executedStatements.filter(
    (statement) =>
      statement.sql.trim().toUpperCase().startsWith("INSERT")
  );

  assert.equal(inserts.length, 1);

  assert.deepEqual(inserts[0].params, [
    50.75,
    "Credential rotation test"
  ]);

  assert.equal(inserts[0].password, "password-v2");

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);
  assert.equal(environment.getQueryCount(), 1);

  const transactions = await service.getAllTransactions();

  assert.equal(transactions.length, 2);

  const matchingTransactions = transactions.filter(
    (row) => row.description === "Credential rotation test"
  );

  assert.equal(matchingTransactions.length, 1);
});

// TEST 8: Connection release after SQL failure
test("SQL execution failures release connections without retrying the statement", async () => {
  const { environment, service } = await setupTest();

  environment.failNextQuery(
    "ER_ACCESS_DENIED_ERROR",
    "Simulated SQL execution failure"
  );

  await assert.rejects(
    () => service.addTransaction(
      99.99,
      "Failed transaction"
    ),
    {
      code: "ER_ACCESS_DENIED_ERROR"
    }
  );

  // SQL execution errors must not trigger credential refresh
  assert.equal(environment.getSecretFetchCount(), 1);
  assert.equal(environment.pools.length, 1);

  // The failed statement must not be automatically retried
  assert.equal(environment.getQueryCount(), 1);

  // The connection must be released
  assert.equal(environment.pools[0].activeCount, 0);
  assert.equal(environment.pools[0].closed, false);

  const transactions = await service.getAllTransactions();

  assertInitialTransaction(transactions);

  assert.equal(environment.getQueryCount(), 2);
});

// TEST 9: Preserve original error during cleanup failure
test("Pool cleanup failure does not hide the original authentication error", async () => {
  const { environment, service } = await setupTest();

  environment.rotatePassword({
    updateSecret: false
  });

  environment.failNextPoolEnd(
    "Simulated pool cleanup failure"
  );

  await assert.rejects(
    () => service.getAllTransactions(),
    {
      code: "ER_ACCESS_DENIED_ERROR",
      message: "Access denied"
    }
  );

  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.pools.length, 2);

  assert.equal(environment.pools[0].closed, false);

  // Cleanup was attempted, even though it failed
  assert.equal(environment.pools[1].endCount, 1);

  assert.equal(environment.getQueryCount(), 0);
});

// TEST 10: Recovery after failed credential refresh
test("The service can recover after an unsuccessful credential refresh", async () => {
  const { environment, service } = await setupTest();

  environment.rotatePassword({
    updateSecret: false
  });

  await assert.rejects(
    () => service.getAllTransactions(),
    {
      code: "ER_ACCESS_DENIED_ERROR"
    }
  );

  assert.equal(environment.pools.length, 2);
  assert.equal(environment.pools[1].closed, true);

  // Simulate Secrets Manager receiving the correct password
  environment.synchronizeSecret();

  const transactions = await service.getAllTransactions();

  assertInitialTransaction(transactions);

  assert.equal(environment.getSecretFetchCount(), 3);
  assert.equal(environment.pools.length, 3);

  assert.equal(environment.pools[0].closed, true);
  assert.equal(environment.pools[1].closed, true);

  assert.equal(environment.pools[2].closed, false);
  assert.equal(environment.pools[2].password, "password-v2");

  assert.equal(environment.getQueryCount(), 1);
});

// TEST 11: Pending connection acquisition
test("Retired pools remain open while connection acquisitions are pending", { timeout: 5000 }, async () => {
  const { environment, service } = await setupTest();

  const originalPool = environment.pools[0];

  const pausedAcquisition =
    environment.pauseNextAcquisition();

  const existingRequest = service.getAllTransactions();

  try {
    await pausedAcquisition.started;

    assert.equal(originalPool.pendingCount, 1);

    environment.rotatePassword();

    const newTransactions =
      await service.getAllTransactions();

    assertInitialTransaction(newTransactions);

    assert.equal(environment.pools.length, 2);
    assert.equal(environment.getSecretFetchCount(), 2);

    // Do not close the original pool while acquisition is pending
    assert.equal(originalPool.closed, false);
    assert.equal(originalPool.endCount, 0);
    assert.equal(originalPool.pendingCount, 1);
  } finally {
    pausedAcquisition.resume();
    await existingRequest;
  }

  // The pending request should recover using the new pool
  const transactions = await existingRequest;

  assertInitialTransaction(transactions);

  assert.equal(originalPool.pendingCount, 0);
  assert.equal(originalPool.activeCount, 0);

  assert.equal(originalPool.closed, true);
  assert.equal(originalPool.endCount, 1);

  assert.equal(originalPool.activeAtEnd, 0);
  assert.equal(originalPool.pendingAtEnd, 0);

  assert.equal(environment.pools.length, 2);
  assert.equal(environment.getSecretFetchCount(), 2);
  assert.equal(environment.getQueryCount(), 2);
});

// TEST 12: Repeated password rotation
test("The service handles multiple password rotations without restarting", async () => {
  const { environment, service } = await setupTest();

  // First password rotation
  environment.rotatePassword();

  assertInitialTransaction(
    await service.getAllTransactions()
  );

  // Second password rotation
  environment.rotatePassword();

  assertInitialTransaction(
    await service.getAllTransactions()
  );

  assert.equal(environment.getSecretFetchCount(), 3);
  assert.equal(environment.pools.length, 3);

  assert.equal(environment.pools[0].password, "password-v1");
  assert.equal(environment.pools[1].password, "password-v2");
  assert.equal(environment.pools[2].password, "password-v3");

  assert.equal(environment.pools[0].closed, true);
  assert.equal(environment.pools[1].closed, true);
  assert.equal(environment.pools[2].closed, false);

  assert.equal(environment.pools[0].endCount, 1);
  assert.equal(environment.pools[1].endCount, 1);

  assert.equal(environment.getQueryCount(), 2);
});

// TEST 13: Normal CRUD operations
test("Transaction CRUD operations return the expected results", async () => {
  const { environment, service } = await setupTest();

  // Create a transaction
  const transactionId = await service.addTransaction(
    75.25,
    "CRUD verification"
  );

  assert.equal(transactionId, 2);

  // Retrieve a specific transaction
  const transaction =
    await service.findTransactionById(transactionId);

  assert.equal(transaction.id, transactionId);
  assert.equal(transaction.amount, "75.25");
  assert.equal(transaction.description, "CRUD verification");

  // Retrieve all transactions
  const transactions = await service.getAllTransactions();

  assert.equal(transactions.length, 2);

  // Delete the created transaction
  const affectedRows =
    await service.deleteTransactionById(transactionId);

  assert.equal(affectedRows, 1);

  // Confirm the transaction no longer exists
  const deletedTransaction =
    await service.findTransactionById(transactionId);

  assert.equal(deletedTransaction, null);

  // Confirm deleting a missing transaction returns zero
  const missingAffectedRows =
    await service.deleteTransactionById(transactionId);

  assert.equal(missingAffectedRows, 0);

  // Test the service-level bulk delete function
  const deletedRows = await service.deleteAllTransactions();

  assert.equal(deletedRows, 1);

  const remainingTransactions =
    await service.getAllTransactions();

  assert.equal(remainingTransactions.length, 0);

  // Verify normal CRUD does not trigger credential refresh
  assert.equal(environment.getSecretFetchCount(), 1);
  assert.equal(environment.pools.length, 1);
  assert.equal(environment.pools[0].closed, false);
  assert.equal(environment.pools[0].activeCount, 0);

  assert.equal(environment.getQueryCount(), 8);
});
