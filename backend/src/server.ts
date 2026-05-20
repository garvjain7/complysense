import app from './app';
import { initDb } from './config/db';
import dotenv from 'dotenv';

dotenv.config();

const PORT = process.env.PORT || 5000;

async function startServer() {
  try {
    console.log('Initializing database schema...');
    await initDb();
  } catch (err) {
    console.error('Critical database initialization warning (Ensure PostgreSQL is running):', err);
  }

  app.listen(PORT, () => {
    console.log(`ComplySense Backend is listening on port ${PORT} in ${process.env.NODE_ENV || 'development'} mode.`);
  });
}

startServer();
