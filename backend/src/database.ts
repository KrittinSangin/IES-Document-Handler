import { readFileSync } from "node:fs";
import { authPlugins } from "mysql2";
import { createPool } from "mysql2/promise";

const { DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME } = process.env;
const pool = DB_HOST && DB_USER && DB_NAME && DB_PASSWORD
  ? createPool({
      ssl: process.env.DB_CA_PATH ? { ca: readFileSync(process.env.DB_CA_PATH), rejectUnauthorized: true } : undefined,
      authPlugins: process.env.DB_PUBLIC_KEY_PATH ? {
        caching_sha2_password: authPlugins.caching_sha2_password({
          serverPublicKey: readFileSync(process.env.DB_PUBLIC_KEY_PATH)
        })
      } : undefined,
      host: DB_HOST, port: Number(DB_PORT ?? 3306),
      user: DB_USER, password: DB_PASSWORD, database: DB_NAME,
      connectionLimit: 5, waitForConnections: false, connectTimeout: 1200
    })
  : undefined;

export async function checkDatabase(): Promise<boolean> {
  if (!pool) return false;
  const connection = await pool.getConnection();
  try {
    await connection.query({ sql: "SELECT 1", timeout: 600 });
    connection.release();
    return true;
  } catch (error) {
    connection.destroy();
    throw error;
  }
}


