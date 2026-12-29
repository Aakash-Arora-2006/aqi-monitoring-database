# Normalization — AQI Monitoring and Management System

## Overview

The schema was designed using normalization up to **Third Normal Form (3NF)**. Nine of the ten tables meet 3NF. `AQI_History` is the exception: it stores `aqi_category`, which can be worked out from `aqi_value`.

---

## Normalization Steps

### 1NF — First Normal Form

**Rule:** Remove repeating groups; each column must contain atomic (indivisible) values.

**Before (Unnormalized):**

| station_id | station_name | pollutants_measured       | readings              |
|-----------|-------------|--------------------------|----------------------|
| 1         | ITO Delhi    | PM2.5, PM10, SO2         | 120.5, 200.3, 15.8   |
| 2         | Anand Vihar  | PM2.5, NO2               | 185.2, 45.6          |

**Problem:** `pollutants_measured` and `readings` contain multiple values (repeating groups).

**After (1NF):**

| station_id | station_name | pollutant | reading_value |
|-----------|-------------|-----------|--------------|
| 1         | ITO Delhi    | PM2.5     | 120.5        |
| 1         | ITO Delhi    | PM10      | 200.3        |
| 1         | ITO Delhi    | SO2       | 15.8         |
| 2         | Anand Vihar  | PM2.5     | 185.2        |
| 2         | Anand Vihar  | NO2       | 45.6         |

✅ Each cell now holds a single atomic value.

---

### 2NF — Second Normal Form

**Rule:** Must be in 1NF + remove **partial dependencies** (non-key attributes must depend on the *entire* composite key).

**Before (1NF but NOT 2NF):**

Composite Key: `(station_id, pollutant)`

| station_id | station_name | city_name | pollutant | reading_value |
|-----------|-------------|----------|-----------|--------------|
| 1         | ITO Delhi    | Delhi     | PM2.5     | 120.5        |
| 1         | ITO Delhi    | Delhi     | PM10      | 200.3        |

**Problem:**
- `station_name` depends only on `station_id` (partial dependency)
- `city_name` depends only on `station_id` (partial dependency)

**After (2NF):**

**Station Table:**

| station_id (PK) | station_name | city_id (FK) |
|-----------------|-------------|-------------|
| 1               | ITO Delhi    | 1           |

**Reading Table:**

| reading_id (PK) | station_id (FK) | pollutant_id (FK) | reading_value |
|-----------------|----------------|-------------------|--------------|
| 1               | 1              | 1                 | 120.5        |
| 2               | 1              | 2                 | 200.3        |

✅ No non-key attribute depends on only part of the primary key.

---

### 3NF — Third Normal Form

**Rule:** Must be in 2NF + remove **transitive dependencies** (non-key attributes must not depend on other non-key attributes).

**Before (2NF but NOT 3NF):**

| station_id | station_name | city_id | city_name | state    |
|-----------|-------------|--------|----------|---------|
| 1         | ITO          | 1      | Delhi     | Delhi    |
| 2         | Marina       | 2      | Chennai   | Tamil Nadu|

**Problem:**
- `city_name` depends on `city_id`, NOT on `station_id` directly (transitive: station_id → city_id → city_name)
- `state` depends on `city_id` (transitive dependency)

**After (3NF):**

**City Table:**

| city_id (PK) | city_name | state      | country |
|-------------|----------|-----------|--------|
| 1           | Delhi     | Delhi      | India   |
| 2           | Chennai   | Tamil Nadu | India   |

**Station Table:**

| station_id (PK) | station_name | city_id (FK) | station_type | is_active |
|-----------------|-------------|-------------|-------------|----------|
| 1               | ITO          | 1           | Continuous   | TRUE     |
| 2               | Marina       | 2           | Continuous   | TRUE     |

✅ No non-key attribute depends on another non-key attribute.

---

## Final Schema

Nine tables meet 3NF. `AQI_History` meets 2NF:

| Table | PK | FKs | Meets 3NF |
|-------|-----|-----|:---:|
| City | city_id | — | ✅ |
| Station | station_id | city_id → City | ✅ |
| Pollutant | pollutant_id | — | ✅ |
| Reading | reading_id | station_id → Station, pollutant_id → Pollutant | ✅ |
| AQI_History | aqi_id | station_id → Station | ❌ (2NF) |
| Alert_Log | alert_id | station_id → Station | ✅ |
| Users | user_id | — | ✅ |
| Weather_Data | weather_id | city_id → City | ✅ |
| Health_Advisory | advisory_id | — | ✅ |
| Report_Log | report_id | user_id → Users | ✅ |

### Notes on Each Table

1. **City** — All attributes (city_name, state, country, lat, lng) depend only on city_id. No transitive dependencies.

2. **Station** — All attributes depend on station_id. City info is referenced via FK, not stored redundantly.

3. **Pollutant** — All attributes (name, formula, unit, safe_limit) depend only on pollutant_id.

4. **Reading** — reading_value and timestamp depend on reading_id. Station and pollutant info referenced via FKs.

5. **AQI_History** — Station is referenced via FK. `aqi_category` depends on `aqi_value`, so this table is **not** in 3NF (see below).

6. **Alert_Log** — Alert details depend on alert_id. Station referenced via FK.

7. **Users** — All user attributes depend only on user_id.

8. **Weather_Data** — Weather metrics depend on weather_id. City referenced via FK.

9. **Health_Advisory** — Advisory messages depend on advisory_id. AQI category is an attribute, not a FK (it's a classification label).

10. **Report_Log** — Report details depend on report_id. User referenced via FK.

---

## Functional Dependencies Summary

```
City:            city_id → {city_name, state, country, latitude, longitude}
Station:         station_id → {city_id, station_name, location_desc, station_type, installation_date, is_active}
Pollutant:       pollutant_id → {pollutant_name, chemical_formula, unit, safe_limit, description}
Reading:         reading_id → {station_id, pollutant_id, reading_value, reading_timestamp, data_quality}
AQI_History:     aqi_id → {station_id, aqi_value, aqi_category, record_date, dominant_pollutant}
Alert_Log:       alert_id → {station_id, alert_type, severity, message, alert_timestamp, is_resolved}
Users:           user_id → {username, email, password_hash, role, created_at}
Weather_Data:    weather_id → {city_id, temperature, humidity, wind_speed, wind_direction, precipitation, recorded_at}
Health_Advisory: advisory_id → {aqi_category, general_message, sensitive_group_message, outdoor_guidance, created_at}
Report_Log:      report_id → {user_id, report_type, parameters, generated_at, status}
```

`AQI_History` also has a dependency between two non-key attributes: `aqi_value → aqi_category`. This is a transitive dependency, so the table is in 2NF but not 3NF. Storing the category makes the dashboard queries simpler, but the two columns must be updated together. `insert_reading_and_compute` does this in one transaction. To reach 3NF, remove `aqi_category` and call `get_aqi_category(aqi_value)` in the queries instead.
