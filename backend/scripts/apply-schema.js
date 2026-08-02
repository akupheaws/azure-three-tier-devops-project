const fs = require('fs');
const path = require('path');
const sql = require('mssql');
require('dotenv').config();

const requiredVariables = ['DB_SERVER', 'DB_USER', 'DB_PASSWORD', 'DB_NAME'];
const missingVariables = requiredVariables.filter((name) => !process.env[name]);

if (missingVariables.length > 0) {
  console.error(`Missing required database variables: ${missingVariables.join(', ')}`);
  process.exit(1);
}

const config = {
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  server: process.env.DB_SERVER,
  database: process.env.DB_NAME,
  port: Number.parseInt(process.env.DB_PORT || '1433', 10),
  options: {
    encrypt: true,
    trustServerCertificate: false,
    enableArithAbort: true,
  },
  connectionTimeout: 30000,
  requestTimeout: 30000,
};

const schemaPath = path.join(__dirname, '..', 'database', 'schema.sql');
const schema = fs.readFileSync(schemaPath, 'utf8');
const batches = schema
  .split(/^\s*GO\s*$/gim)
  .map((batch) => batch.trim())
  .filter(Boolean);

async function applySchema() {
  let pool;

  try {
    pool = await sql.connect(config);
    console.log(`Connected to ${config.server}/${config.database}`);

    for (const [index, batch] of batches.entries()) {
      await pool.request().batch(batch);
      console.log(`Applied SQL batch ${index + 1} of ${batches.length}`);
    }

    console.log('Database schema applied successfully');
  } catch (error) {
    console.error('Database schema deployment failed:', error.message);
    process.exitCode = 1;
  } finally {
    if (pool) {
      await pool.close();
    }
  }
}

applySchema();
