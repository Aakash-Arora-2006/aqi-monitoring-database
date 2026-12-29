-- ============================================================
-- AQI Monitoring and Management System
-- Stored Procedures, Functions, Triggers, Cursors
-- ============================================================

USE aqi_system;

-- ============================================================
-- FUNCTION: calculate_aqi
-- Calculates AQI sub-index for a given pollutant value
-- Uses Indian National AQI breakpoint formula
-- ============================================================
DELIMITER //

CREATE FUNCTION calculate_aqi(
    p_value DECIMAL(10,2),
    p_pollutant_type VARCHAR(50)
)
RETURNS DECIMAL(6,2)
DETERMINISTIC
BEGIN
    DECLARE v_aqi DECIMAL(6,2);
    DECLARE v_i_lo DECIMAL(10,2);
    DECLARE v_i_hi DECIMAL(10,2);
    DECLARE v_c_lo DECIMAL(10,2);
    DECLARE v_c_hi DECIMAL(10,2);

    -- Indian National AQI Breakpoints
    -- Each band is tested by its upper limit only, so no value can fall between two bands.
    IF p_pollutant_type = 'PM2.5' THEN
        IF p_value <= 30 THEN
            SET v_c_lo = 0; SET v_c_hi = 30; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 60 THEN
            SET v_c_lo = 31; SET v_c_hi = 60; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 90 THEN
            SET v_c_lo = 61; SET v_c_hi = 90; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 120 THEN
            SET v_c_lo = 91; SET v_c_hi = 120; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 250 THEN
            SET v_c_lo = 121; SET v_c_hi = 250; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 250; SET v_c_hi = 500; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSEIF p_pollutant_type = 'PM10' THEN
        IF p_value <= 50 THEN
            SET v_c_lo = 0; SET v_c_hi = 50; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 100 THEN
            SET v_c_lo = 51; SET v_c_hi = 100; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 250 THEN
            SET v_c_lo = 101; SET v_c_hi = 250; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 350 THEN
            SET v_c_lo = 251; SET v_c_hi = 350; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 430 THEN
            SET v_c_lo = 351; SET v_c_hi = 430; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 430; SET v_c_hi = 600; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSEIF p_pollutant_type = 'SO2' THEN
        IF p_value <= 40 THEN
            SET v_c_lo = 0; SET v_c_hi = 40; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 80 THEN
            SET v_c_lo = 41; SET v_c_hi = 80; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 380 THEN
            SET v_c_lo = 81; SET v_c_hi = 380; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 800 THEN
            SET v_c_lo = 381; SET v_c_hi = 800; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 1600 THEN
            SET v_c_lo = 801; SET v_c_hi = 1600; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 1600; SET v_c_hi = 2400; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSEIF p_pollutant_type = 'NO2' THEN
        IF p_value <= 40 THEN
            SET v_c_lo = 0; SET v_c_hi = 40; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 80 THEN
            SET v_c_lo = 41; SET v_c_hi = 80; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 180 THEN
            SET v_c_lo = 81; SET v_c_hi = 180; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 280 THEN
            SET v_c_lo = 181; SET v_c_hi = 280; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 400 THEN
            SET v_c_lo = 281; SET v_c_hi = 400; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 400; SET v_c_hi = 600; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSEIF p_pollutant_type = 'O3' THEN
        IF p_value <= 50 THEN
            SET v_c_lo = 0; SET v_c_hi = 50; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 100 THEN
            SET v_c_lo = 51; SET v_c_hi = 100; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 168 THEN
            SET v_c_lo = 101; SET v_c_hi = 168; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 208 THEN
            SET v_c_lo = 169; SET v_c_hi = 208; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 748 THEN
            SET v_c_lo = 209; SET v_c_hi = 748; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 748; SET v_c_hi = 1000; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSEIF p_pollutant_type = 'CO' THEN
        IF p_value <= 1 THEN
            SET v_c_lo = 0; SET v_c_hi = 1; SET v_i_lo = 0; SET v_i_hi = 50;
        ELSEIF p_value <= 2 THEN
            SET v_c_lo = 1.1; SET v_c_hi = 2; SET v_i_lo = 51; SET v_i_hi = 100;
        ELSEIF p_value <= 10 THEN
            SET v_c_lo = 2.1; SET v_c_hi = 10; SET v_i_lo = 101; SET v_i_hi = 200;
        ELSEIF p_value <= 17 THEN
            SET v_c_lo = 10.1; SET v_c_hi = 17; SET v_i_lo = 201; SET v_i_hi = 300;
        ELSEIF p_value <= 34 THEN
            SET v_c_lo = 17.1; SET v_c_hi = 34; SET v_i_lo = 301; SET v_i_hi = 400;
        ELSE
            SET v_c_lo = 34; SET v_c_hi = 50; SET v_i_lo = 401; SET v_i_hi = 500;
        END IF;

    ELSE
        -- Unknown pollutant, return value as-is
        RETURN p_value;
    END IF;

    -- AQI Sub-index formula: I = ((I_hi - I_lo) / (C_hi - C_lo)) * (C - C_lo) + I_lo
    -- A value between two published bands (such as PM2.5 = 30.5) starts at the bottom of the higher band.
    IF v_c_hi = v_c_lo THEN
        SET v_aqi = v_i_lo;
    ELSE
        SET v_aqi = ((v_i_hi - v_i_lo) / (v_c_hi - v_c_lo)) * (GREATEST(p_value, v_c_lo) - v_c_lo) + v_i_lo;
    END IF;

    -- Clamp to 0-500
    IF v_aqi < 0 THEN SET v_aqi = 0; END IF;
    IF v_aqi > 500 THEN SET v_aqi = 500; END IF;

    RETURN ROUND(v_aqi, 2);
END //

DELIMITER ;

-- ============================================================
-- FUNCTION: get_aqi_category
-- Returns AQI category string from AQI value
-- ============================================================
DELIMITER //

CREATE FUNCTION get_aqi_category(p_aqi DECIMAL(6,2))
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    IF p_aqi <= 50 THEN
        RETURN 'Good';
    ELSEIF p_aqi <= 100 THEN
        RETURN 'Satisfactory';
    ELSEIF p_aqi <= 200 THEN
        RETURN 'Moderate';
    ELSEIF p_aqi <= 300 THEN
        RETURN 'Poor';
    ELSEIF p_aqi <= 400 THEN
        RETURN 'Very Poor';
    ELSE
        RETURN 'Severe';
    END IF;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: insert_reading_and_compute
-- Inserts a new reading and computes AQI
-- Uses TRANSACTION with COMMIT/ROLLBACK
-- ============================================================
DELIMITER //

CREATE PROCEDURE insert_reading_and_compute(
    IN p_station_id INT,
    IN p_pollutant_id INT,
    IN p_reading_value DECIMAL(10,2),
    IN p_data_quality VARCHAR(20)
)
BEGIN
    DECLARE v_pollutant_name VARCHAR(50);
    DECLARE v_chemical_formula VARCHAR(20);
    DECLARE v_sub_aqi DECIMAL(6,2);
    DECLARE v_max_aqi DECIMAL(6,2) DEFAULT 0;
    DECLARE v_dominant VARCHAR(50);
    DECLARE v_category VARCHAR(50);
    DECLARE v_today DATE;
    DECLARE v_existing_aqi_id INT;

    -- Error handler for rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error in insert_reading_and_compute. Transaction rolled back.';
    END;

    START TRANSACTION;

    SET v_today = CURDATE();

    -- Get pollutant info
    SELECT pollutant_name, chemical_formula
    INTO v_pollutant_name, v_chemical_formula
    FROM Pollutant WHERE pollutant_id = p_pollutant_id;

    -- Insert the reading
    INSERT INTO Reading (station_id, pollutant_id, reading_value, reading_timestamp, data_quality)
    VALUES (p_station_id, p_pollutant_id, p_reading_value, NOW(), p_data_quality);

    -- Calculate AQI sub-index for this pollutant
    SET v_sub_aqi = calculate_aqi(p_reading_value, v_chemical_formula);

    -- Find the maximum AQI across all pollutants for this station today
    -- (the overall AQI is the max of all sub-indices)
    SELECT COALESCE(MAX(calculate_aqi(r.reading_value, p2.chemical_formula)), 0),
           COALESCE(
               (SELECT p3.chemical_formula FROM Reading r2
                JOIN Pollutant p3 ON r2.pollutant_id = p3.pollutant_id
                WHERE r2.station_id = p_station_id AND DATE(r2.reading_timestamp) = v_today
                ORDER BY calculate_aqi(r2.reading_value, p3.chemical_formula) DESC LIMIT 1),
               v_chemical_formula
           )
    INTO v_max_aqi, v_dominant
    FROM Reading r
    JOIN Pollutant p2 ON r.pollutant_id = p2.pollutant_id
    WHERE r.station_id = p_station_id AND DATE(r.reading_timestamp) = v_today;

    -- Ensure current reading is considered
    IF v_sub_aqi > v_max_aqi THEN
        SET v_max_aqi = v_sub_aqi;
        SET v_dominant = v_chemical_formula;
    END IF;

    -- Get category
    SET v_category = get_aqi_category(v_max_aqi);

    -- Check if AQI_History record exists for this station today
    SELECT aqi_id INTO v_existing_aqi_id
    FROM AQI_History
    WHERE station_id = p_station_id AND record_date = v_today
    LIMIT 1;

    IF v_existing_aqi_id IS NOT NULL THEN
        -- Update existing record
        UPDATE AQI_History
        SET aqi_value = v_max_aqi,
            aqi_category = v_category,
            dominant_pollutant = v_dominant
        WHERE aqi_id = v_existing_aqi_id;
    ELSE
        -- Insert new record
        INSERT INTO AQI_History (station_id, aqi_value, aqi_category, record_date, dominant_pollutant)
        VALUES (p_station_id, v_max_aqi, v_category, v_today, v_dominant);
    END IF;

    -- Alerts are created only by the after_reading_insert trigger, so each reading is reported once.

    COMMIT;

    -- Return computed values
    SELECT v_max_aqi AS computed_aqi, v_category AS aqi_category, v_dominant AS dominant_pollutant;
END //

DELIMITER ;

-- ============================================================
-- TRIGGER: after_reading_insert
-- The only place where AQI threshold alerts are created. It runs for every new reading,
-- whether it comes from insert_reading_and_compute or a direct INSERT.
-- Sub-index above 300: Critical, above 200: High, above 100: Medium
-- ============================================================
DELIMITER //

CREATE TRIGGER after_reading_insert
AFTER INSERT ON Reading
FOR EACH ROW
BEGIN
    DECLARE v_formula VARCHAR(20);
    DECLARE v_sub_aqi DECIMAL(6,2);
    DECLARE v_category VARCHAR(50);
    DECLARE v_station_name VARCHAR(150);

    -- Get pollutant formula
    SELECT chemical_formula INTO v_formula
    FROM Pollutant WHERE pollutant_id = NEW.pollutant_id;

    -- Calculate sub-index
    SET v_sub_aqi = calculate_aqi(NEW.reading_value, v_formula);
    SET v_category = get_aqi_category(v_sub_aqi);

    -- Get station name for alert message
    SELECT station_name INTO v_station_name
    FROM Station WHERE station_id = NEW.station_id;

    IF v_sub_aqi > 100 THEN
        INSERT INTO Alert_Log (station_id, alert_type, severity, message, alert_timestamp)
        VALUES (
            NEW.station_id,
            'AQI_Threshold',
            CASE
                WHEN v_sub_aqi > 300 THEN 'Critical'
                WHEN v_sub_aqi > 200 THEN 'High'
                ELSE 'Medium'
            END,
            CONCAT(v_formula, ' at ', v_station_name, ' has reached AQI ', ROUND(v_sub_aqi), ' (', v_category, ').'),
            NEW.reading_timestamp
        );
    END IF;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: generate_city_report (USES CURSOR)
-- Generates an aggregated report for a given city
-- Iterates through all stations and their readings using a cursor
-- ============================================================
DELIMITER //

CREATE PROCEDURE generate_city_report(
    IN p_city_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_station_id INT;
    DECLARE v_station_name VARCHAR(150);
    DECLARE v_city_name VARCHAR(100);
    DECLARE v_report_id INT;

    -- Cursor declaration: iterate through all stations in the city
    DECLARE station_cursor CURSOR FOR
        SELECT station_id, station_name
        FROM Station
        WHERE city_id = p_city_id AND is_active = TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    -- Get city name
    SELECT city_name INTO v_city_name FROM City WHERE city_id = p_city_id;

    -- Log the report generation
    INSERT INTO Report_Log (user_id, report_type, parameters, status)
    VALUES (p_user_id, 'Daily', CONCAT('{"city_id": ', p_city_id, ', "city": "', v_city_name, '", "date": "', CURDATE(), '"}'), 'Pending');

    SET v_report_id = LAST_INSERT_ID();

    -- Create temp table for report data
    DROP TEMPORARY TABLE IF EXISTS tmp_city_report;
    CREATE TEMPORARY TABLE tmp_city_report (
        station_name VARCHAR(150),
        latest_aqi DECIMAL(6,2),
        aqi_category VARCHAR(50),
        dominant_pollutant VARCHAR(50),
        total_readings INT,
        avg_pm25 DECIMAL(10,2),
        avg_pm10 DECIMAL(10,2),
        max_pm25 DECIMAL(10,2),
        max_pm10 DECIMAL(10,2)
    );

    -- Open cursor and iterate
    OPEN station_cursor;

    read_loop: LOOP
        FETCH station_cursor INTO v_station_id, v_station_name;
        IF v_done THEN
            LEAVE read_loop;
        END IF;

        -- Insert aggregated data for each station
        INSERT INTO tmp_city_report
        SELECT
            v_station_name,
            COALESCE(ah.aqi_value, 0),
            COALESCE(ah.aqi_category, 'N/A'),
            COALESCE(ah.dominant_pollutant, 'N/A'),
            (SELECT COUNT(*) FROM Reading WHERE station_id = v_station_id AND DATE(reading_timestamp) = CURDATE()),
            (SELECT COALESCE(AVG(r.reading_value), 0) FROM Reading r JOIN Pollutant p ON r.pollutant_id = p.pollutant_id WHERE r.station_id = v_station_id AND p.chemical_formula = 'PM2.5' AND DATE(r.reading_timestamp) = CURDATE()),
            (SELECT COALESCE(AVG(r.reading_value), 0) FROM Reading r JOIN Pollutant p ON r.pollutant_id = p.pollutant_id WHERE r.station_id = v_station_id AND p.chemical_formula = 'PM10' AND DATE(r.reading_timestamp) = CURDATE()),
            (SELECT COALESCE(MAX(r.reading_value), 0) FROM Reading r JOIN Pollutant p ON r.pollutant_id = p.pollutant_id WHERE r.station_id = v_station_id AND p.chemical_formula = 'PM2.5' AND DATE(r.reading_timestamp) = CURDATE()),
            (SELECT COALESCE(MAX(r.reading_value), 0) FROM Reading r JOIN Pollutant p ON r.pollutant_id = p.pollutant_id WHERE r.station_id = v_station_id AND p.chemical_formula = 'PM10' AND DATE(r.reading_timestamp) = CURDATE())
        FROM AQI_History ah
        WHERE ah.station_id = v_station_id AND ah.record_date = CURDATE()
        LIMIT 1;

        -- If no AQI history for today, insert with defaults
        IF ROW_COUNT() = 0 THEN
            INSERT INTO tmp_city_report VALUES (v_station_name, 0, 'N/A', 'N/A', 0, 0, 0, 0, 0);
        END IF;
    END LOOP;

    CLOSE station_cursor;

    -- Update report status
    UPDATE Report_Log SET status = 'Completed' WHERE report_id = v_report_id;

    -- Return report data
    SELECT * FROM tmp_city_report;

    DROP TEMPORARY TABLE IF EXISTS tmp_city_report;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: get_dashboard_data
-- Returns comprehensive dashboard information
-- ============================================================
DELIMITER //

CREATE PROCEDURE get_dashboard_data()
BEGIN
    -- Result Set 1: Latest AQI per station with city info
    SELECT
        s.station_id,
        s.station_name,
        c.city_name,
        c.state,
        ah.aqi_value,
        ah.aqi_category,
        ah.dominant_pollutant,
        ah.record_date
    FROM AQI_History ah
    JOIN Station s ON ah.station_id = s.station_id
    JOIN City c ON s.city_id = c.city_id
    WHERE ah.record_date = (
        SELECT MAX(record_date) FROM AQI_History WHERE station_id = ah.station_id
    )
    ORDER BY ah.aqi_value DESC;

    -- Result Set 2: Recent alerts (last 20)
    SELECT
        al.alert_id,
        al.alert_type,
        al.severity,
        al.message,
        al.alert_timestamp,
        al.is_resolved,
        s.station_name,
        c.city_name
    FROM Alert_Log al
    JOIN Station s ON al.station_id = s.station_id
    JOIN City c ON s.city_id = c.city_id
    ORDER BY al.alert_timestamp DESC
    LIMIT 20;

    -- Result Set 3: City-wise average AQI, using each station's own latest record
    SELECT
        c.city_id,
        c.city_name,
        c.state,
        ROUND(AVG(ah.aqi_value), 2) AS avg_aqi,
        get_aqi_category(AVG(ah.aqi_value)) AS avg_category,
        COUNT(DISTINCT s.station_id) AS station_count
    FROM City c
    JOIN Station s ON c.city_id = s.city_id
    JOIN AQI_History ah ON s.station_id = ah.station_id
    WHERE ah.record_date = (
        SELECT MAX(record_date) FROM AQI_History WHERE station_id = s.station_id
    )
    GROUP BY c.city_id, c.city_name, c.state
    ORDER BY avg_aqi DESC;

    -- Result Set 4: Weather data
    SELECT
        c.city_name,
        w.temperature,
        w.humidity,
        w.wind_speed,
        w.wind_direction,
        w.precipitation,
        w.recorded_at
    FROM Weather_Data w
    JOIN City c ON w.city_id = c.city_id
    WHERE w.recorded_at = (
        SELECT MAX(recorded_at) FROM Weather_Data WHERE city_id = w.city_id
    )
    ORDER BY c.city_name;

    -- Result Set 5: Number of unresolved alerts (Result Set 2 holds only the latest 20)
    SELECT COUNT(*) AS active_alerts FROM Alert_Log WHERE is_resolved = FALSE;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: get_all_reports_data
-- Returns data for the reports page
-- ============================================================
DELIMITER //

CREATE PROCEDURE get_all_reports_data()
BEGIN
    -- Result Set 1: AQI History (all records)
    SELECT
        ah.aqi_id,
        s.station_name,
        c.city_name,
        ah.aqi_value,
        ah.aqi_category,
        ah.dominant_pollutant,
        ah.record_date
    FROM AQI_History ah
    JOIN Station s ON ah.station_id = s.station_id
    JOIN City c ON s.city_id = c.city_id
    ORDER BY ah.record_date DESC, ah.aqi_value DESC;

    -- Result Set 2: Report Log
    SELECT
        rl.report_id,
        u.username,
        rl.report_type,
        rl.parameters,
        rl.generated_at,
        rl.status
    FROM Report_Log rl
    JOIN Users u ON rl.user_id = u.user_id
    ORDER BY rl.generated_at DESC;

    -- Result Set 3: Health Advisories
    SELECT * FROM Health_Advisory ORDER BY advisory_id;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: get_stations_and_pollutants
-- Returns stations and pollutants for dropdown forms
-- ============================================================
DELIMITER //

CREATE PROCEDURE get_stations_and_pollutants()
BEGIN
    SELECT s.station_id, s.station_name, c.city_name
    FROM Station s
    JOIN City c ON s.city_id = c.city_id
    WHERE s.is_active = TRUE
    ORDER BY c.city_name, s.station_name;

    SELECT pollutant_id, pollutant_name, chemical_formula, unit
    FROM Pollutant
    ORDER BY pollutant_name;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE: get_cities
-- Returns all cities
-- ============================================================
DELIMITER //

CREATE PROCEDURE get_cities()
BEGIN
    SELECT city_id, city_name, state, country FROM City ORDER BY city_name;
END //

DELIMITER ;
