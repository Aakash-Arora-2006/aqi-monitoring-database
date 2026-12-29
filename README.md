# AQI Monitoring Database

A full-stack project that stores air pollution readings, turns them into an Air Quality Index (AQI) and raises alerts when the air is unhealthy. The AQI logic runs inside MySQL; a small Express API passes it to a React website.

## Problem

Raw pollutant readings such as "185.4 µg/m³ of PM2.5" are hard to act on. This project converts each reading to a 0–500 AQI value and a category (Good to Severe), stores the history, and shows alerts and health advice for stations in 11 Indian cities.

![Dashboard](docs/screenshots/dashboard.png)

## Features

- **AQI calculation** for six pollutants (PM2.5, PM10, NO₂, SO₂, CO, O₃) in a MySQL function
- **Alerts** from one database trigger: above 100 Medium, above 200 High, above 300 Critical
- **Data entry page** that saves a reading and shows the calculated AQI
- **City reports** from a stored procedure that uses a cursor
- **Dashboard** with station AQI, alerts, weather and city averages

| Submit a reading | Generate a city report |
|---|---|
| ![Data entry](docs/screenshots/data-entry.png) | ![Reports](docs/screenshots/reports.png) |

## Tech stack

| Part | Tools |
|---|---|
| Database | MySQL 8.0: 10 tables, functions, stored procedures, trigger, cursor, transactions |
| Backend | Node.js, Express, mysql2 |
| Frontend | React, React Router, Vite |

```
database/   tables, procedures, trigger and sample data
backend/    Express API (server.js)
frontend/   React website (src/pages has the three pages)
docs/       ER diagram, normalization notes, screenshots
```

See the [ER diagram](docs/er_diagram.md) and [normalization notes](docs/normalization.md). Nine of the ten tables meet 3NF. `AQI_History` is in 2NF because it stores the category next to the AQI value that decides it.

## How to run

You need MySQL 8.0 and Node.js 20.19+ or 22.12+.

**1. Database.** Run this from the project's main folder.

> **Warning:** this deletes any existing database called `aqi_system` and creates it again.

```
mysql -u root -p -e "source database/setup.sql"
```

**2. Backend.** Copy `backend/.env.example` to `backend/.env` and enter your own MySQL password in the new file. Git ignores `.env`.

```
cd backend
npm ci
npm start
```

**3. Frontend**, in a second terminal:

```
cd frontend
npm ci --legacy-peer-deps
npm run dev
```

Open http://localhost:3000. `--legacy-peer-deps` is needed because the installed React plugin does not list Vite 8 as supported.

## API

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/health` | Check the database connection |
| GET | `/api/dashboard` | Station AQI, alerts, city averages, weather |
| GET | `/api/stations-pollutants` | Choices for the data entry form |
| GET | `/api/cities` | City list |
| POST | `/api/readings` | Save a reading and calculate its AQI |
| GET | `/api/alerts` | Latest 50 alerts |
| GET | `/api/reports` | AQI history, report log, advisories |
| POST | `/api/reports/generate` | Create a city report |
| GET | `/api/advisories` | Health advice by category |

## Test results

Checked locally with the sample data:

- 180,006 pollutant values gave AQI values from 0 to 500, and AQI never fell as pollution rose
- PM2.5 of 185.4 gives AQI 350 (Very Poor) and adds exactly one alert
- All nine API routes and all three pages worked in Microsoft Edge

There is no automated test suite in this repository.

## Limitations

- It uses sample data, not live sensors.
- There is no login, so run it only on your own computer.
- City averages use each station's latest record, so the dates behind one average can differ.
- City reports cover the current day only, so stations without a reading today show 0.
- The sample AQI history was entered by hand, so its values can differ from the AQI calculated from the sample readings.
- The layout is not adapted for phones: the Dashboard and Reports pages are wider than a phone screen.
