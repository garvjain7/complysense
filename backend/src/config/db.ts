import { Pool } from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const pool = new Pool({
  host: process.env.DB_HOST,
  port: parseInt(process.env.DB_PORT || '5432'),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});

export async function initDb() {
  const client = await pool.connect();
  try {
    console.log('Successfully connected to PostgreSQL database.');
    
    // Create base table for active institutional scores
    await client.query(`
      CREATE TABLE IF NOT EXISTS institutions (
        id SERIAL PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        overall_score INTEGER DEFAULT 0,
        dpdp_status VARCHAR(100) DEFAULT 'NOT STARTED',
        active_assessments INTEGER DEFAULT 0,
        open_gaps INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);
    
    // Seed default row if empty
    const checkRes = await client.query('SELECT COUNT(*) FROM institutions');
    if (parseInt(checkRes.rows[0].count) === 0) {
      console.log('Seeding default database records into PostgreSQL...');
      await client.query(`
        INSERT INTO institutions (name, overall_score, dpdp_status, active_assessments, open_gaps)
        VALUES ('ComplySense University', 74, 'PARTIALLY COMPLIANT', 3, 5);
      `);
    }
  } catch (err) {
    console.error('Error during PostgreSQL tables verification:', err);
    throw err;
  } finally {
    client.release();
  }
}

export default pool;
