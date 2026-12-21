const express = require("express");
const transactionService = require("./TransactionService");

const app = express();
const port = Number(process.env.PORT || 3000);

const trustedOrigin =
  process.env.TRUSTED_ORIGIN ||
  "https://calebcloudshopdemo.co.uk";

const safeMethods = new Set(["GET", "HEAD", "OPTIONS"]);

app.disable("x-powered-by");

// CSRF protection for state-changing requests
app.use((req, res, next) => {
  if (safeMethods.has(req.method)) {
    return next();
  }

  const origin = req.get("Origin");

  if (origin !== trustedOrigin) {
    return res.status(403).json({
      message: "Request rejected by CSRF protection"
    });
  }

  next();
});

app.use(express.json({ limit: "100kb" }));

// Health check
app.get("/health", (req, res) => {
  res.status(200).json({
    status: "healthy",
    service: "cloudshop-backend"
  });
});

// Add a transaction
app.post("/transaction", async (req, res, next) => {
  try {
    const { amount, desc } = req.body || {};
    const numericAmount = Number(amount);

    if (
      amount === undefined ||
      amount === null ||
      amount === "" ||
      !Number.isFinite(numericAmount) ||
      numericAmount <= 0 ||
      typeof desc !== "string" ||
      !desc.trim() ||
      desc.length > 255
    ) {
      return res.status(400).json({
        message: "Provide a positive amount and a description of 1-255 characters"
      });
    }

    const id = await transactionService.addTransaction(
      numericAmount,
      desc.trim()
    );

    res.status(201).json({
      message: "Transaction added successfully",
      id
    });
  } catch (error) {
    next(error);
  }
});

// Retrieve all transactions
app.get("/transaction", async (req, res, next) => {
  try {
    const transactions =
      await transactionService.getAllTransactions();

    res.status(200).json({
      result: transactions
    });
  } catch (error) {
    next(error);
  }
});

// Retrieve one transaction
app.get("/transaction/:id", async (req, res, next) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        message: "Invalid transaction ID"
      });
    }

    const transaction =
      await transactionService.findTransactionById(id);

    if (!transaction) {
      return res.status(404).json({
        message: "Transaction not found"
      });
    }

    res.status(200).json(transaction);
  } catch (error) {
    next(error);
  }
});

// Delete one transaction
app.delete("/transaction/:id", async (req, res, next) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        message: "Invalid transaction ID"
      });
    }

    const deleted =
      await transactionService.deleteTransactionById(id);

    if (deleted === 0) {
      return res.status(404).json({
        message: "Transaction not found"
      });
    }

    res.status(200).json({
      message: "Transaction deleted successfully"
    });
  } catch (error) {
    next(error);
  }
});

// Delete all transactions
// Disabled until administrative authentication is implemented.

// Handle unknown API routes
app.use((req, res) => {
  res.status(404).json({
    message: "Endpoint not found"
  });
});

// Centralized error handling
app.use((error, req, res, next) => {
  console.error("API error:", error);

  res.status(500).json({
    message: "An internal server error occurred"
  });
});

// Initialize database before accepting requests
async function startServer() {
  try {
    await transactionService.initializeDatabase();

    app.listen(port, "0.0.0.0", () => {
      console.log(`CloudShop backend listening on port ${port}`);
    });
  } catch (error) {
    console.error("Backend startup failed:", error);
    process.exitCode = 1;
  }
}

if (require.main === module) {
  startServer();
}

module.exports = app;