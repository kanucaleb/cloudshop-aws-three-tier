const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");

const trustedOrigin = "https://calebcloudshopdemo.co.uk";

process.env.TRUSTED_ORIGIN = trustedOrigin;

const servicePath = require.resolve("../TransactionService");

let writeCalls = 0;

// Replace the real database service with a mock
require.cache[servicePath] = {
  id: servicePath,
  filename: servicePath,
  loaded: true,
  exports: {
    initializeDatabase: async () => {},

    getAllTransactions: async () => [
      {
        id: 1,
        amount: "25.50",
        description: "Mock transaction"
      }
    ],

    addTransaction: async () => {
      writeCalls++;
      return 2;
    },

    deleteTransactionById: async () => {
      writeCalls++;
      return 1;
    }
  }
};

const app = require("../index");

let server;
let baseUrl;

// Start a temporary local HTTP server
before(async () => {
  await new Promise((resolve, reject) => {
    server = app.listen(0, "127.0.0.1", resolve);
    server.once("error", reject);
  });

  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

// Shut down the server after testing
after(async () => {
  if (server) {
    await new Promise((resolve, reject) => {
      server.close((error) => {
        if (error) reject(error);
        else resolve();
      });
    });
  }
});

// Reusable HTTP request function
async function request(method, path, origin) {
  const headers = {};

  if (origin !== undefined) {
    headers.Origin = origin;
  }

  const options = {
    method,
    headers
  };

  if (method === "POST") {
    headers["Content-Type"] = "application/json";

    options.body = JSON.stringify({
      amount: 25.50,
      desc: "CSRF test transaction"
    });
  }

  return fetch(`${baseUrl}${path}`, options);
}

// Read-only requests
test("GET health without Origin returns 200", async () => {
  const response = await request("GET", "/health");

  assert.equal(response.status, 200);
  await response.json();
});

test("GET transactions without Origin returns 200", async () => {
  const response = await request("GET", "/transaction");

  assert.equal(response.status, 200);

  const data = await response.json();

  assert.equal(data.result.length, 1);
});

// State-changing request scenarios
const scenarios = [
  {
    method: "POST",
    path: "/transaction",
    origin: trustedOrigin,
    expected: 201,
    name: "trusted origin"
  },
  {
    method: "POST",
    path: "/transaction",
    origin: "https://untrusted.example",
    expected: 403,
    name: "untrusted origin"
  },
  {
    method: "POST",
    path: "/transaction",
    expected: 403,
    name: "missing origin"
  },
  {
    method: "DELETE",
    path: "/transaction/1",
    origin: trustedOrigin,
    expected: 200,
    name: "trusted origin"
  },
  {
    method: "DELETE",
    path: "/transaction/1",
    origin: "https://untrusted.example",
    expected: 403,
    name: "untrusted origin"
  },
  {
    method: "DELETE",
    path: "/transaction/1",
    expected: 403,
    name: "missing origin"
  },
  {
    method: "POST",
    path: "/transaction",
    origin: "http://calebcloudshopdemo.co.uk",
    expected: 403,
    name: "incorrect protocol"
  },
  {
    method: "POST",
    path: "/transaction",
    origin: "https://calebcloudshopdemo.co.uk.example.com",
    expected: 403,
    name: "lookalike domain"
  },
  {
    method: "POST",
    path: "/transaction",
    origin: "null",
    expected: 403,
    name: "null origin"
  }
];

for (const scenario of scenarios) {
  test(
    `${scenario.method} with ${scenario.name} returns ${scenario.expected}`,
    async () => {
      const previousWriteCalls = writeCalls;

      const response = await request(
        scenario.method,
        scenario.path,
        scenario.origin
      );

      assert.equal(response.status, scenario.expected);

      const data = await response.json();

      if (scenario.expected === 403) {
        assert.equal(
          data.message,
          "Request rejected by CSRF protection"
        );

        assert.equal(writeCalls, previousWriteCalls);
      } else {
        assert.equal(writeCalls, previousWriteCalls + 1);
      }
    }
  );
}