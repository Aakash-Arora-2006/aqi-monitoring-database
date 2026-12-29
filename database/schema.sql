-- ============================================================
-- AQI Monitoring and Management System
-- Database Schema (DDL)
-- ============================================================

CREATE DATABASE IF NOT EXISTS aqi_system;
USE aqi_system;

-- ============================================================
-- TABLE 1: City
-- Stores city/location information
-- ============================================================
CREATE TABLE IF NOT EXISTS City (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'India',
    latitude DECIMAL(10, 7),
    longitude DECIMAL(10, 7),
    UNIQUE KEY uk_city_state (city_name, state)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 2: Station
-- Monitoring stations within cities
-- ============================================================
CREATE TABLE IF NOT EXISTS Station (
    station_id INT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    station_name VARCHAR(150) NOT NULL,
    location_desc VARCHAR(255),
    station_type ENUM('Continuous', 'Manual', 'Automatic') NOT NULL DEFAULT 'Continuous',
    installation_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_station_city FOREIGN KEY (city_id)
        REFERENCES City(city_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 3: Pollutant
-- Types of pollutants measured
-- ============================================================
CREATE TABLE IF NOT EXISTS Pollutant (
    pollutant_id INT AUTO_INCREMENT PRIMARY KEY,
    pollutant_name VARCHAR(50) NOT NULL UNIQUE,
    chemical_formula VARCHAR(20),
    unit VARCHAR(20) NOT NULL,
    safe_limit DECIMAL(10, 2),
    description TEXT
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 4: Reading
-- Individual pollutant readings from stations
-- ============================================================
CREATE TABLE IF NOT EXISTS Reading (
    reading_id INT AUTO_INCREMENT PRIMARY KEY,
    station_id INT NOT NULL,
    pollutant_id INT NOT NULL,
    reading_value DECIMAL(10, 2) NOT NULL,
    reading_timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_quality ENUM('Good', 'Moderate', 'Poor', 'Invalid') NOT NULL DEFAULT 'Good',
    CONSTRAINT fk_reading_station FOREIGN KEY (station_id)
        REFERENCES Station(station_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reading_pollutant FOREIGN KEY (pollutant_id)
        REFERENCES Pollutant(pollutant_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_reading_value CHECK (reading_value >= 0)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 5: AQI_History
-- Computed AQI values per station per day
-- ============================================================
CREATE TABLE IF NOT EXISTS AQI_History (
    aqi_id INT AUTO_INCREMENT PRIMARY KEY,
    station_id INT NOT NULL,
    aqi_value DECIMAL(6, 2) NOT NULL,
    aqi_category VARCHAR(50) NOT NULL,
    record_date DATE NOT NULL,
    dominant_pollutant VARCHAR(50),
    CONSTRAINT fk_aqi_station FOREIGN KEY (station_id)
        REFERENCES Station(station_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_aqi_value CHECK (aqi_value >= 0 AND aqi_value <= 500)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 6: Alert_Log
-- Alerts generated when AQI exceeds thresholds
-- ============================================================
CREATE TABLE IF NOT EXISTS Alert_Log (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    station_id INT NOT NULL,
    alert_type ENUM('AQI_Threshold', 'Rapid_Change', 'Equipment_Failure', 'Data_Quality') NOT NULL,
    severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL,
    message TEXT NOT NULL,
    alert_timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_resolved BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_alert_station FOREIGN KEY (station_id)
        REFERENCES Station(station_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 7: Users
-- System users (admins, analysts, operators)
-- ============================================================
CREATE TABLE IF NOT EXISTS Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin', 'Analyst', 'Operator', 'Viewer') NOT NULL DEFAULT 'Viewer',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 8: Weather_Data
-- Weather conditions for cities
-- ============================================================
CREATE TABLE IF NOT EXISTS Weather_Data (
    weather_id INT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    temperature DECIMAL(5, 2),
    humidity DECIMAL(5, 2),
    wind_speed DECIMAL(5, 2),
    wind_direction VARCHAR(10),
    precipitation DECIMAL(5, 2) DEFAULT 0.00,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_weather_city FOREIGN KEY (city_id)
        REFERENCES City(city_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_humidity CHECK (humidity >= 0 AND humidity <= 100)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 9: Health_Advisory
-- Health advisories based on AQI categories
-- ============================================================
CREATE TABLE IF NOT EXISTS Health_Advisory (
    advisory_id INT AUTO_INCREMENT PRIMARY KEY,
    aqi_category VARCHAR(50) NOT NULL UNIQUE,
    general_message TEXT NOT NULL,
    sensitive_group_message TEXT NOT NULL,
    outdoor_guidance TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 10: Report_Log
-- Log of generated reports
-- ============================================================
CREATE TABLE IF NOT EXISTS Report_Log (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    report_type ENUM('Daily', 'Weekly', 'Monthly', 'Custom') NOT NULL,
    parameters TEXT,
    generated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Completed', 'Failed') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_report_user FOREIGN KEY (user_id)
        REFERENCES Users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- INDEXES for performance
-- ============================================================
CREATE INDEX idx_reading_timestamp ON Reading(reading_timestamp);
CREATE INDEX idx_reading_station ON Reading(station_id);
CREATE INDEX idx_aqi_date ON AQI_History(record_date);
CREATE INDEX idx_alert_timestamp ON Alert_Log(alert_timestamp);
CREATE INDEX idx_weather_recorded ON Weather_Data(recorded_at);
