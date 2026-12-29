-- ============================================================
-- AQI Monitoring and Management System
-- Master Setup Script
-- Run this file to set up the entire database
-- Usage (from the main project folder): mysql -u root -p -e "source database/setup.sql"
-- ============================================================

-- The SQL files are UTF-8; without this, Windows garbles symbols such as µg/m³
SET NAMES utf8mb4;

-- Drop database if exists (fresh install)
DROP DATABASE IF EXISTS aqi_system;

-- Create schema
SOURCE database/schema.sql;

-- Load stored procedures, functions, and triggers
SOURCE database/procedures.sql;

-- Load sample data
SOURCE database/seed_data.sql;

-- Verification queries
SELECT '=== Setup Complete ===' AS status;
SELECT COUNT(*) AS city_count FROM City;
SELECT COUNT(*) AS station_count FROM Station;
SELECT COUNT(*) AS pollutant_count FROM Pollutant;
SELECT COUNT(*) AS reading_count FROM Reading;
SELECT COUNT(*) AS aqi_history_count FROM AQI_History;
SELECT COUNT(*) AS alert_count FROM Alert_Log;
SELECT COUNT(*) AS user_count FROM Users;
SELECT COUNT(*) AS weather_count FROM Weather_Data;
SELECT COUNT(*) AS advisory_count FROM Health_Advisory;
SELECT COUNT(*) AS report_count FROM Report_Log;

-- Test the calculate_aqi function
SELECT '=== Testing calculate_aqi ===' AS status;
SELECT calculate_aqi(185.40, 'PM2.5') AS aqi_for_pm25_185;
SELECT calculate_aqi(290.10, 'PM10') AS aqi_for_pm10_290;
SELECT get_aqi_category(calculate_aqi(185.40, 'PM2.5')) AS category;
