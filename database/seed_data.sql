-- ============================================================
-- AQI Monitoring and Management System
-- Sample Data (DML)
-- ============================================================

USE aqi_system;

-- ============================================================
-- Cities (11 rows)
-- ============================================================
INSERT INTO City (city_name, state, country, latitude, longitude) VALUES
('Delhi', 'Delhi', 'India', 28.6139391, 77.2090212),
('Mumbai', 'Maharashtra', 'India', 19.0759837, 72.8776559),
('Bengaluru', 'Karnataka', 'India', 12.9715987, 77.5945627),
('Chennai', 'Tamil Nadu', 'India', 13.0826802, 80.2707184),
('Kolkata', 'West Bengal', 'India', 22.5726459, 88.3638953),
('Hyderabad', 'Telangana', 'India', 17.3850440, 78.4866710),
('Pune', 'Maharashtra', 'India', 18.5204303, 73.8567437),
('Lucknow', 'Uttar Pradesh', 'India', 26.8467088, 80.9461592),
('Patiala', 'Punjab', 'India', 30.3398000, 76.3869000),
('Patna', 'Bihar', 'India', 25.6093239, 85.1235252),
('Srinagar', 'Jammu and Kashmir', 'India', 34.0836708, 74.7972825);

-- ============================================================
-- Stations (21 rows)
-- ============================================================
INSERT INTO Station (city_id, station_name, location_desc, station_type, installation_date, is_active) VALUES
(1, 'ITO', 'Income Tax Office, Central Delhi', 'Continuous', '2018-01-15', TRUE),
(1, 'Anand Vihar', 'Anand Vihar Bus Terminal', 'Continuous', '2017-06-20', TRUE),
(1, 'RK Puram', 'R.K. Puram Sector 1', 'Continuous', '2019-03-10', TRUE),
(2, 'Bandra-Worli', 'Bandra Worli Sea Link Area', 'Continuous', '2018-09-01', TRUE),
(2, 'Mazgaon', 'Mazgaon Dock Road', 'Automatic', '2019-11-15', TRUE),
(3, 'BTM Layout', 'BTM Layout 2nd Stage', 'Continuous', '2019-01-10', TRUE),
(3, 'Peenya', 'Peenya Industrial Area', 'Continuous', '2018-07-22', TRUE),
(4, 'Manali', 'Manali Industrial Area, Chennai', 'Continuous', '2017-12-01', TRUE),
(4, 'Velachery', 'Velachery Main Road', 'Automatic', '2020-02-14', TRUE),
(5, 'Victoria Memorial', 'Queens Way, Kolkata', 'Continuous', '2018-04-05', TRUE),
(5, 'Jadavpur', 'Jadavpur University Campus', 'Manual', '2019-08-18', TRUE),
(6, 'Jubilee Hills', 'Road No. 36, Jubilee Hills', 'Continuous', '2019-05-25', TRUE),
(7, 'Shivajinagar', 'Shivajinagar, Pune', 'Continuous', '2018-11-30', TRUE),
(7, 'Hadapsar', 'Hadapsar Industrial Estate', 'Automatic', '2020-06-10', TRUE),
(8, 'Talkatora', 'Talkatora Industrial Area, Lucknow', 'Continuous', '2019-09-01', TRUE),
(9, 'Model Town', 'Model Town, Patiala', 'Continuous', '2020-03-15', TRUE),
(9, 'Rajpura Road', 'Rajpura Road Industrial Area, Patiala', 'Automatic', '2021-01-10', TRUE),
(10, 'IGSC Planetarium', 'IGSC Planetarium Complex, Patna', 'Continuous', '2019-04-20', TRUE),
(10, 'Collectorate', 'Collectorate, Patna City', 'Automatic', '2020-08-12', TRUE),
(11, 'Rajbagh', 'Rajbagh, Srinagar', 'Continuous', '2020-05-01', TRUE),
(11, 'Parimpora', 'Parimpora Industrial Area, Srinagar', 'Automatic', '2021-06-15', TRUE);

-- ============================================================
-- Pollutants (6 rows)
-- ============================================================
INSERT INTO Pollutant (pollutant_name, chemical_formula, unit, safe_limit, description) VALUES
('PM2.5', 'PM2.5', 'µg/m³', 60.00, 'Fine particulate matter with diameter less than 2.5 micrometers'),
('PM10', 'PM10', 'µg/m³', 100.00, 'Particulate matter with diameter less than 10 micrometers'),
('Sulfur Dioxide', 'SO2', 'µg/m³', 80.00, 'Colorless gas produced by burning fossil fuels'),
('Nitrogen Dioxide', 'NO2', 'µg/m³', 80.00, 'Reddish-brown gas from vehicle emissions'),
('Ozone', 'O3', 'µg/m³', 100.00, 'Ground-level ozone formed by chemical reactions'),
('Carbon Monoxide', 'CO', 'mg/m³', 4.00, 'Colorless odorless gas from incomplete combustion');

-- ============================================================
-- Readings (40 rows)
-- ============================================================
INSERT INTO Reading (station_id, pollutant_id, reading_value, reading_timestamp, data_quality) VALUES
-- Delhi ITO
(1, 1, 185.40, '2026-05-01 08:00:00', 'Good'),
(1, 2, 290.10, '2026-05-01 08:00:00', 'Good'),
(1, 3, 18.50, '2026-05-01 08:00:00', 'Good'),
(1, 4, 52.30, '2026-05-01 08:00:00', 'Good'),
(1, 5, 38.20, '2026-05-01 08:00:00', 'Good'),
(1, 6, 1.80, '2026-05-01 08:00:00', 'Good'),
-- Delhi Anand Vihar
(2, 1, 245.60, '2026-05-01 08:00:00', 'Good'),
(2, 2, 380.20, '2026-05-01 08:00:00', 'Good'),
(2, 3, 22.40, '2026-05-01 08:00:00', 'Good'),
(2, 4, 68.90, '2026-05-01 08:00:00', 'Good'),
-- Delhi RK Puram
(3, 1, 160.30, '2026-05-01 08:00:00', 'Good'),
(3, 2, 250.80, '2026-05-01 08:00:00', 'Good'),
-- Mumbai Bandra-Worli
(4, 1, 78.50, '2026-05-01 08:00:00', 'Good'),
(4, 2, 120.30, '2026-05-01 08:00:00', 'Good'),
(4, 3, 12.60, '2026-05-01 08:00:00', 'Good'),
(4, 4, 35.20, '2026-05-01 08:00:00', 'Good'),
(4, 5, 42.10, '2026-05-01 08:00:00', 'Good'),
(4, 6, 0.90, '2026-05-01 08:00:00', 'Good'),
-- Mumbai Mazgaon
(5, 1, 92.10, '2026-05-01 08:00:00', 'Good'),
(5, 2, 145.60, '2026-05-01 08:00:00', 'Good'),
-- Bengaluru BTM
(6, 1, 45.80, '2026-05-01 08:00:00', 'Good'),
(6, 2, 78.50, '2026-05-01 08:00:00', 'Good'),
(6, 3, 8.90, '2026-05-01 08:00:00', 'Good'),
(6, 4, 28.40, '2026-05-01 08:00:00', 'Good'),
-- Bengaluru Peenya
(7, 1, 68.30, '2026-05-01 08:00:00', 'Good'),
(7, 2, 110.50, '2026-05-01 08:00:00', 'Good'),
-- Chennai Manali
(8, 1, 55.20, '2026-05-01 08:00:00', 'Good'),
(8, 2, 95.40, '2026-05-01 08:00:00', 'Good'),
(8, 3, 15.30, '2026-05-01 08:00:00', 'Good'),
-- Chennai Velachery
(9, 1, 42.10, '2026-05-01 08:00:00', 'Good'),
(9, 2, 72.80, '2026-05-01 08:00:00', 'Good'),
-- Kolkata Victoria Memorial
(10, 1, 98.50, '2026-05-01 08:00:00', 'Good'),
(10, 2, 165.30, '2026-05-01 08:00:00', 'Good'),
(10, 4, 48.70, '2026-05-01 08:00:00', 'Good'),
-- Kolkata Jadavpur
(11, 1, 82.40, '2026-05-01 08:00:00', 'Good'),
(11, 2, 140.60, '2026-05-01 08:00:00', 'Moderate'),
-- Hyderabad Jubilee Hills
(12, 1, 52.30, '2026-05-01 08:00:00', 'Good'),
(12, 2, 88.70, '2026-05-01 08:00:00', 'Good'),
-- Pune Shivajinagar
(13, 1, 48.90, '2026-05-01 08:00:00', 'Good'),
-- Lucknow Talkatora
(15, 1, 175.20, '2026-05-01 08:00:00', 'Good'),
-- Patiala Model Town
(16, 1, 125.60, '2026-05-01 08:00:00', 'Good'),
(16, 2, 195.40, '2026-05-01 08:00:00', 'Good'),
(16, 3, 20.10, '2026-05-01 08:00:00', 'Good'),
(16, 4, 55.80, '2026-05-01 08:00:00', 'Good'),
(16, 5, 35.60, '2026-05-01 08:00:00', 'Good'),
(16, 6, 1.50, '2026-05-01 08:00:00', 'Good'),
-- Patiala Rajpura Road
(17, 1, 142.30, '2026-05-01 08:00:00', 'Good'),
(17, 2, 220.50, '2026-05-01 08:00:00', 'Good'),
(17, 4, 62.40, '2026-05-01 08:00:00', 'Good'),
-- Patna IGSC Planetarium
(18, 1, 155.80, '2026-05-01 08:00:00', 'Good'),
(18, 2, 240.60, '2026-05-01 08:00:00', 'Good'),
(18, 3, 25.40, '2026-05-01 08:00:00', 'Good'),
(18, 4, 72.30, '2026-05-01 08:00:00', 'Good'),
(18, 6, 2.10, '2026-05-01 08:00:00', 'Good'),
-- Patna Collectorate
(19, 1, 138.50, '2026-05-01 08:00:00', 'Good'),
(19, 2, 210.30, '2026-05-01 08:00:00', 'Good'),
(19, 4, 65.70, '2026-05-01 08:00:00', 'Good'),
-- Srinagar Rajbagh
(20, 1, 32.40, '2026-05-01 08:00:00', 'Good'),
(20, 2, 55.80, '2026-05-01 08:00:00', 'Good'),
(20, 3, 6.20, '2026-05-01 08:00:00', 'Good'),
(20, 4, 18.90, '2026-05-01 08:00:00', 'Good'),
(20, 5, 42.50, '2026-05-01 08:00:00', 'Good'),
-- Srinagar Parimpora
(21, 1, 48.60, '2026-05-01 08:00:00', 'Good'),
(21, 2, 82.30, '2026-05-01 08:00:00', 'Good'),
(21, 4, 28.50, '2026-05-01 08:00:00', 'Good');

-- ============================================================
-- Users (5 rows)
-- ============================================================
INSERT INTO Users (username, email, password_hash, role) VALUES
('admin', 'admin@example.com', SHA2(UUID(), 256), 'Admin'),
('analyst_priya', 'priya@example.com', SHA2(UUID(), 256), 'Analyst'),
('operator_raj', 'raj@example.com', SHA2(UUID(), 256), 'Operator'),
('viewer_sara', 'sara@example.com', SHA2(UUID(), 256), 'Viewer'),
('analyst_amit', 'amit@example.com', SHA2(UUID(), 256), 'Analyst');

-- ============================================================
-- Weather Data (8 rows, one per city)
-- ============================================================
INSERT INTO Weather_Data (city_id, temperature, humidity, wind_speed, wind_direction, precipitation, recorded_at) VALUES
(1, 42.50, 25.00, 12.30, 'NW', 0.00, '2026-05-01 08:00:00'),
(2, 34.20, 72.50, 18.60, 'SW', 2.50, '2026-05-01 08:00:00'),
(3, 28.80, 55.00, 8.40, 'SE', 0.00, '2026-05-01 08:00:00'),
(4, 36.10, 68.30, 14.20, 'E', 0.00, '2026-05-01 08:00:00'),
(5, 35.60, 78.00, 10.50, 'S', 5.20, '2026-05-01 08:00:00'),
(6, 33.40, 45.00, 9.80, 'NE', 0.00, '2026-05-01 08:00:00'),
(7, 31.20, 50.00, 7.60, 'W', 0.00, '2026-05-01 08:00:00'),
(8, 40.80, 30.00, 15.40, 'NW', 0.00, '2026-05-01 08:00:00'),
(9, 38.50, 35.00, 11.20, 'NW', 0.00, '2026-05-01 08:00:00'),
(10, 39.20, 55.00, 8.50, 'E', 0.00, '2026-05-01 08:00:00'),
(11, 22.10, 42.00, 5.80, 'N', 0.00, '2026-05-01 08:00:00');

-- ============================================================
-- Health Advisory (6 rows, one per AQI category)
-- ============================================================
INSERT INTO Health_Advisory (aqi_category, general_message, sensitive_group_message, outdoor_guidance) VALUES
('Good', 'Air quality is satisfactory and poses little or no risk.', 'No special precautions needed.', 'Enjoy outdoor activities freely.'),
('Satisfactory', 'Air quality is acceptable. Minor concern for sensitive individuals.', 'People with respiratory issues should limit prolonged outdoor exertion.', 'Outdoor activities are generally safe.'),
('Moderate', 'May cause breathing discomfort to sensitive people on prolonged exposure.', 'Children, elderly, and people with respiratory/heart conditions should reduce outdoor activity.', 'Limit prolonged outdoor exertion. Take breaks indoors.'),
('Poor', 'May cause breathing discomfort to most people on prolonged exposure.', 'Avoid all outdoor physical activities. Use air purifiers indoors.', 'Minimize outdoor activities. Wear N95 masks if going outside.'),
('Very Poor', 'May cause respiratory illness on prolonged exposure. Effect on healthy people.', 'Stay indoors. Keep windows and doors closed. Use air purifiers.', 'Avoid outdoor activities entirely. Seek medical help if symptoms arise.'),
('Severe', 'May cause severe health impacts. Affects healthy people seriously.', 'Medical emergency possible. Stay indoors with air purification. Seek immediate medical help for symptoms.', 'DO NOT go outside. All outdoor activities must be cancelled.');

-- ============================================================
-- AQI History (sample starting values)
-- ============================================================
INSERT INTO AQI_History (station_id, aqi_value, aqi_category, record_date, dominant_pollutant) VALUES
(1, 236.00, 'Poor', '2026-05-01', 'PM2.5'),
(2, 312.00, 'Very Poor', '2026-05-01', 'PM2.5'),
(3, 210.00, 'Poor', '2026-05-01', 'PM2.5'),
(4, 108.00, 'Moderate', '2026-05-01', 'PM2.5'),
(5, 122.00, 'Moderate', '2026-05-01', 'PM2.5'),
(6, 45.00, 'Good', '2026-05-01', 'PM2.5'),
(7, 88.00, 'Satisfactory', '2026-05-01', 'PM2.5'),
(8, 55.00, 'Satisfactory', '2026-05-01', 'PM2.5'),
(9, 38.00, 'Good', '2026-05-01', 'PM2.5'),
(10, 132.00, 'Moderate', '2026-05-01', 'PM2.5'),
(11, 112.00, 'Moderate', '2026-05-01', 'PM2.5'),
(12, 52.00, 'Satisfactory', '2026-05-01', 'PM2.5'),
(13, 48.00, 'Good', '2026-05-01', 'PM2.5'),
(15, 225.00, 'Poor', '2026-05-01', 'PM2.5'),
(16, 165.00, 'Moderate', '2026-05-01', 'PM2.5'),
(17, 188.00, 'Moderate', '2026-05-01', 'PM2.5'),
(18, 205.00, 'Poor', '2026-05-01', 'PM2.5'),
(19, 180.00, 'Moderate', '2026-05-01', 'PM2.5'),
(20, 32.00, 'Good', '2026-05-01', 'PM2.5'),
(21, 48.00, 'Good', '2026-05-01', 'PM2.5');

-- ============================================================
-- Alert Log (1 row; the trigger creates the AQI threshold alerts from the readings above)
-- ============================================================
INSERT INTO Alert_Log (station_id, alert_type, severity, message, alert_timestamp, is_resolved) VALUES
(2, 'Rapid_Change', 'Medium', 'PM2.5 levels at Anand Vihar increased by 45% in the last 2 hours.', '2026-05-01 10:00:00', FALSE);

-- ============================================================
-- Report Log (3 rows)
-- ============================================================
INSERT INTO Report_Log (user_id, report_type, parameters, generated_at, status) VALUES
(1, 'Daily', '{"city_id": 1, "date": "2026-05-01"}', '2026-05-01 18:00:00', 'Completed'),
(2, 'Weekly', '{"city_id": 2, "week": "2026-W18"}', '2026-05-01 18:30:00', 'Completed'),
(1, 'Monthly', '{"month": "2026-04"}', '2026-05-01 19:00:00', 'Completed');
