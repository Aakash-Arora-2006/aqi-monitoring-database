# ER Diagram — AQI Monitoring and Management System

## Entity-Relationship Diagram

```mermaid
erDiagram
    CITY {
        INT city_id PK
        VARCHAR city_name
        VARCHAR state
        VARCHAR country
        DECIMAL latitude
        DECIMAL longitude
    }

    STATION {
        INT station_id PK
        INT city_id FK
        VARCHAR station_name
        VARCHAR location_desc
        VARCHAR station_type
        DATE installation_date
        BOOLEAN is_active
    }

    POLLUTANT {
        INT pollutant_id PK
        VARCHAR pollutant_name
        VARCHAR chemical_formula
        VARCHAR unit
        DECIMAL safe_limit
        TEXT description
    }

    READING {
        INT reading_id PK
        INT station_id FK
        INT pollutant_id FK
        DECIMAL reading_value
        DATETIME reading_timestamp
        VARCHAR data_quality
    }

    AQI_HISTORY {
        INT aqi_id PK
        INT station_id FK
        DECIMAL aqi_value
        VARCHAR aqi_category
        DATE record_date
        VARCHAR dominant_pollutant
    }

    ALERT_LOG {
        INT alert_id PK
        INT station_id FK
        VARCHAR alert_type
        VARCHAR severity
        TEXT message
        DATETIME alert_timestamp
        BOOLEAN is_resolved
    }

    USERS {
        INT user_id PK
        VARCHAR username
        VARCHAR email
        VARCHAR password_hash
        VARCHAR role
        DATETIME created_at
    }

    WEATHER_DATA {
        INT weather_id PK
        INT city_id FK
        DECIMAL temperature
        DECIMAL humidity
        DECIMAL wind_speed
        VARCHAR wind_direction
        DECIMAL precipitation
        DATETIME recorded_at
    }

    HEALTH_ADVISORY {
        INT advisory_id PK
        VARCHAR aqi_category
        TEXT general_message
        TEXT sensitive_group_message
        TEXT outdoor_guidance
        DATETIME created_at
    }

    REPORT_LOG {
        INT report_id PK
        INT user_id FK
        VARCHAR report_type
        TEXT parameters
        DATETIME generated_at
        VARCHAR status
    }

    %% Relationships
    CITY ||--o{ STATION : "has"
    CITY ||--o{ WEATHER_DATA : "records"
    STATION ||--o{ READING : "produces"
    STATION ||--o{ AQI_HISTORY : "tracks"
    STATION ||--o{ ALERT_LOG : "generates"
    POLLUTANT ||--o{ READING : "measured_in"
    USERS ||--o{ REPORT_LOG : "generates"
```

## Entities and Attributes

### Core Entities

| Entity | Primary Key | Attributes |
|--------|-------------|------------|
| **City** | `city_id` | city_name, state, country, latitude, longitude |
| **Station** | `station_id` | city_id (FK), station_name, location_desc, station_type, installation_date, is_active |
| **Pollutant** | `pollutant_id` | pollutant_name, chemical_formula, unit, safe_limit, description |
| **Reading** | `reading_id` | station_id (FK), pollutant_id (FK), reading_value, reading_timestamp, data_quality |

### Processing Entities

| Entity | Primary Key | Attributes |
|--------|-------------|------------|
| **AQI_History** | `aqi_id` | station_id (FK), aqi_value, aqi_category, record_date, dominant_pollutant |
| **Alert_Log** | `alert_id` | station_id (FK), alert_type, severity, message, alert_timestamp, is_resolved |

### Management Entities

| Entity | Primary Key | Attributes |
|--------|-------------|------------|
| **Users** | `user_id` | username, email, password_hash, role, created_at |
| **Weather_Data** | `weather_id` | city_id (FK), temperature, humidity, wind_speed, wind_direction, precipitation, recorded_at |
| **Health_Advisory** | `advisory_id` | aqi_category, general_message, sensitive_group_message, outdoor_guidance, created_at |
| **Report_Log** | `report_id` | user_id (FK), report_type, parameters, generated_at, status |

## Relationships and Cardinality

| Relationship | Cardinality | Description |
|-------------|-------------|-------------|
| City → Station | 1:N | A city can have multiple monitoring stations |
| City → Weather_Data | 1:N | A city has multiple weather records over time |
| Station → Reading | 1:N | A station produces many pollutant readings |
| Station → AQI_History | 1:N | A station has an AQI history over time |
| Station → Alert_Log | 1:N | A station can generate many alerts |
| Pollutant → Reading | 1:N | A pollutant type appears in many readings |
| Users → Report_Log | 1:N | A user can generate many reports |

## Participation Constraints

- Every **Station** must belong to exactly one **City** (total participation)
- Every **Reading** must reference one **Station** and one **Pollutant** (total participation)
- Every **AQI_History** record must reference one **Station** (total participation)
- Every **Alert_Log** entry must reference one **Station** (total participation)
- Every **Weather_Data** record must reference one **City** (total participation)
- Every **Report_Log** must reference one **User** (total participation)
