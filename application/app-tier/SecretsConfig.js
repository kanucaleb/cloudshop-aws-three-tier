const {
  SecretsManagerClient,
  GetSecretValueCommand
} = require("@aws-sdk/client-secrets-manager");

const client = new SecretsManagerClient({
  region: process.env.AWS_REGION || "eu-west-2"
});

async function getDatabaseCredentials() {
  const secretId = process.env.DB_SECRET_ARN;

  if (!secretId) {
    throw new Error("DB_SECRET_ARN environment variable is required");
  }

  const response = await client.send(
    new GetSecretValueCommand({
      SecretId: secretId
    })
  );

  if (!response.SecretString) {
    throw new Error("Database secret has no SecretString");
  }

  const credentials = JSON.parse(response.SecretString);

  if (!credentials.username || !credentials.password) {
    throw new Error("Database secret is missing username or password");
  }

  return credentials;
}

module.exports = {
  getDatabaseCredentials
};