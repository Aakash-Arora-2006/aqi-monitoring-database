// ============================================================
// AQI Monitoring System — Backend Server (Thin Layer)
// NO business logic here. All processing done via MySQL stored procedures.
// ============================================================

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

const app = express();
// Only the frontend may call this API from a browser
app.use(cors({ origin: process.env.FRONTEND_URL || 'http://localhost:3000' }));
app.use(express.json());

// ============================================================
// MySQL Connection Pool
// ============================================================
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'aqi_system',
  waitForConnections: true,
  connectionLimit: 10,
});

// Log the full error on the server, but send only a general message to the browser
function sendError(res, label, err) {
  console.error(`${label} error:`, err);
  res.status(500).json({ error: 'Something went wrong. Please try again later.' });
}

// Health check
app.get('/api/health', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT 1 AS ok');
    res.json({ status: 'ok', database: 'connected' });
  } catch (err) {
    console.error('Health check error:', err);
    res.status(500).json({ status: 'error', database: 'unavailable' });
  }
});

// ============================================================
// ROUTE: Dashboard Data
// Calls stored procedure get_dashboard_data()
// ============================================================
app.get('/api/dashboard', async (req, res) => {
  try {
    const [results] = await pool.query('CALL get_dashboard_data()');
    res.json({
      stations: results[0],   // Latest AQI per station
      alerts: results[1],     // Recent alerts
      cityAvg: results[2],    // City-wise average AQI
      weather: results[3],    // Weather data
      activeAlerts: results[4][0].active_alerts, // Count of all unresolved alerts
    });
  } catch (err) {
    sendError(res, 'Dashboard', err);
  }
});

// ============================================================
// ROUTE: Get Stations and Pollutants (for forms)
// Calls stored procedure get_stations_and_pollutants()
// ============================================================
app.get('/api/stations-pollutants', async (req, res) => {
  try {
    const [results] = await pool.query('CALL get_stations_and_pollutants()');
    res.json({
      stations: results[0],
      pollutants: results[1],
    });
  } catch (err) {
    sendError(res, 'Stations/Pollutants', err);
  }
});

// ============================================================
// ROUTE: Get Cities
// Calls stored procedure get_cities()
// ============================================================
app.get('/api/cities', async (req, res) => {
  try {
    const [results] = await pool.query('CALL get_cities()');
    res.json(results[0]);
  } catch (err) {
    sendError(res, 'Cities', err);
  }
});

// ============================================================
// ROUTE: Submit Reading
// Calls stored procedure insert_reading_and_compute()
// ============================================================
app.post('/api/readings', async (req, res) => {
  try {
    const { station_id, pollutant_id, reading_value, data_quality } = req.body;

    if (!station_id || !pollutant_id || reading_value === undefined) {
      return res.status(400).json({ error: 'Missing required fields: station_id, pollutant_id, reading_value' });
    }

    const [results] = await pool.query(
      'CALL insert_reading_and_compute(?, ?, ?, ?)',
      [station_id, pollutant_id, reading_value, data_quality || 'Good']
    );

    res.json({
      message: 'Reading submitted and AQI computed successfully',
      result: results[0][0],
    });
  } catch (err) {
    sendError(res, 'Reading submission', err);
  }
});

// ============================================================
// ROUTE: Get Alerts
// Direct query to Alert_Log table
// ============================================================
app.get('/api/alerts', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT al.*, s.station_name, c.city_name
      FROM Alert_Log al
      JOIN Station s ON al.station_id = s.station_id
      JOIN City c ON s.city_id = c.city_id
      ORDER BY al.alert_timestamp DESC
      LIMIT 50
    `);
    res.json(rows);
  } catch (err) {
    sendError(res, 'Alerts', err);
  }
});

// ============================================================
// ROUTE: Get Reports Data
// Calls stored procedure get_all_reports_data()
// ============================================================
app.get('/api/reports', async (req, res) => {
  try {
    const [results] = await pool.query('CALL get_all_reports_data()');
    res.json({
      aqiHistory: results[0],
      reportLog: results[1],
      advisories: results[2],
    });
  } catch (err) {
    sendError(res, 'Reports', err);
  }
});

// ============================================================
// ROUTE: Generate City Report (uses cursor-based procedure)
// ============================================================
app.post('/api/reports/generate', async (req, res) => {
  try {
    const { city_id, user_id } = req.body;

    if (!city_id) {
      return res.status(400).json({ error: 'Missing required field: city_id' });
    }

    const [results] = await pool.query(
      'CALL generate_city_report(?, ?)',
      [city_id, user_id || 1]
    );

    res.json({
      message: 'Report generated successfully',
      report: results[0],
    });
  } catch (err) {
    sendError(res, 'Report generation', err);
  }
});

// ============================================================
// ROUTE: Get Health Advisories
// ============================================================
app.get('/api/advisories', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM Health_Advisory ORDER BY advisory_id');
    res.json(rows);
  } catch (err) {
    sendError(res, 'Advisories', err);
  }
});

// ============================================================
// Errors raised before a route runs, such as invalid JSON
// ============================================================
app.use((err, req, res, next) => {
  if (err.status === 400) {
    return res.status(400).json({ error: 'Invalid request' });
  }
  sendError(res, 'Request', err);
});

// ============================================================
// Start Server
// ============================================================
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`\n🌍 AQI Backend Server running on http://localhost:${PORT}`);
  console.log(`📊 Dashboard:  GET  http://localhost:${PORT}/api/dashboard`);
  console.log(`📝 Readings:   POST http://localhost:${PORT}/api/readings`);
  console.log(`🔔 Alerts:     GET  http://localhost:${PORT}/api/alerts`);
  console.log(`📋 Reports:    GET  http://localhost:${PORT}/api/reports`);
  console.log(`🏥 Advisories: GET  http://localhost:${PORT}/api/advisories`);
  console.log(`❤️  Health:     GET  http://localhost:${PORT}/api/health\n`);
});
