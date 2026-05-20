import express from 'express';
import cors from 'cors';
import pool from './config/db';
import axios from 'axios';

const app = express();

app.use(cors());
app.use(express.json());

// Main metrics endpoint fetching live values from PostgreSQL and inspecting Python AI health
app.get('/api/dashboard/stats', async (req, res) => {
  try {
    // 1. Query database for active institution row
    const dbRes = await pool.query('SELECT * FROM institutions ORDER BY id ASC LIMIT 1');
    if (dbRes.rows.length === 0) {
      return res.status(404).json({ error: 'No active institution configuration found in database.' });
    }
    const inst = dbRes.rows[0];

    // 2. Perform live check on the FastAPI AI service
    let aiStatus = 'OFFLINE';
    try {
      const aiServiceUrl = process.env.AI_SERVICE_URL || 'http://localhost:8000';
      const aiHealthRes = await axios.get(`${aiServiceUrl}/health`, { timeout: 1500 });
      if (aiHealthRes.status === 200 && aiHealthRes.data.status === 'OK') {
        aiStatus = 'ONLINE';
      }
    } catch (err) {
      // AI Service is unreachable, keep it OFFLINE
    }

    // 3. Assemble and return metrics
    return res.json({
      institutionName: inst.name,
      overallScore: inst.overall_score,
      dpdpStatus: inst.dpdp_status,
      activeAssessments: inst.active_assessments,
      openGaps: inst.open_gaps,
      databaseStatus: 'CONNECTED',
      aiServiceStatus: aiStatus
    });
  } catch (err: any) {
    console.error('API Error in /api/dashboard/stats:', err.message);
    return res.status(500).json({
      error: 'Internal Server Error',
      details: err.message,
      databaseStatus: 'DISCONNECTED',
      aiServiceStatus: 'OFFLINE'
    });
  }
});

export default app;
