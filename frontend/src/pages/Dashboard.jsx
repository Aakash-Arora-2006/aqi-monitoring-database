import { useState, useEffect } from 'react'
import { api } from '../api'
import { getAqiBadgeClass, getAqiColor, getSeverityClass, formatDateTime } from '../utils'
import { AlertTriangle, Thermometer, Droplets, Wind as WindIcon, MapPin, Activity } from 'lucide-react'

export default function Dashboard() {
  const [data, setData] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)

  useEffect(() => {
    api.getDashboard()
      .then(setData)
      .catch(e => setError(e.message))
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <div className="loading-container"><div className="spinner" /><p>Loading dashboard...</p></div>
  if (error) return <div className="page"><div className="toast toast-error">⚠️ {error} — Make sure the backend is running on port 5000 and the database is set up.</div></div>

  const { stations = [], alerts = [], cityAvg = [], weather = [], activeAlerts = 0 } = data || {}

  return (
    <div className="page">
      <div className="page-header">
        <h1>Air Quality Dashboard</h1>
        <p>AQI across Indian cities (sample data)</p>
      </div>

      {/* Stats Summary */}
      <div className="grid-4" style={{ marginBottom: 28 }}>
        <div className="glass-card stat-card">
          <div className="stat-value" style={{ color: 'var(--accent)' }}>{cityAvg.length}</div>
          <div className="stat-label">Cities Monitored</div>
        </div>
        <div className="glass-card stat-card">
          <div className="stat-value" style={{ color: 'var(--aqi-satisfactory)' }}>{stations.length}</div>
          <div className="stat-label">Active Stations</div>
        </div>
        <div className="glass-card stat-card">
          <div className="stat-value" style={{ color: 'var(--aqi-moderate)' }}>
            {stations.length > 0 ? Math.round(stations.reduce((s, st) => s + Number(st.aqi_value), 0) / stations.length) : 0}
          </div>
          <div className="stat-label">Average AQI</div>
        </div>
        <div className="glass-card stat-card">
          <div className="stat-value" style={{ color: 'var(--aqi-very-poor)' }}>
            {activeAlerts}
          </div>
          <div className="stat-label">Active Alerts</div>
        </div>
      </div>

      {/* AQI Cards */}
      <div className="section-title"><Activity size={18} className="icon" /> Station-wise AQI</div>
      <div className="grid-3" style={{ marginBottom: 32 }}>
        {stations.map(s => (
          <div className="glass-card aqi-card" key={s.station_id}>
            <div className="aqi-glow" style={{ background: getAqiColor(s.aqi_category) }} />
            <span className={getAqiBadgeClass(s.aqi_category)}>{s.aqi_category}</span>
            <div className="aqi-value" style={{ color: getAqiColor(s.aqi_category) }}>
              {Math.round(Number(s.aqi_value))}
            </div>
            <div className="aqi-station">{s.station_name}</div>
            <div className="aqi-city"><MapPin size={12} style={{ verticalAlign: -1 }} /> {s.city_name}, {s.state}</div>
            <div className="aqi-pollutant">Dominant: {s.dominant_pollutant || 'N/A'}</div>
          </div>
        ))}
      </div>

      {/* Bottom Row: Alerts + Weather */}
      <div className="grid-2">
        {/* Alerts */}
        <div className="glass-card" style={{ maxHeight: 420, overflowY: 'auto' }}>
          <div className="section-title"><AlertTriangle size={18} className="icon" /> Recent Alerts</div>
          {alerts.length === 0 && <div className="empty-state">No alerts</div>}
          {alerts.slice(0, 10).map(a => (
            <div className="alert-item" key={a.alert_id}>
              <div className={`alert-dot ${getSeverityClass(a.severity)}`} />
              <div>
                <div className="alert-message">{a.message}</div>
                <div className="alert-meta">{a.station_name} · {formatDateTime(a.alert_timestamp)}</div>
              </div>
            </div>
          ))}
        </div>

        {/* Weather */}
        <div className="glass-card">
          <div className="section-title"><Thermometer size={18} className="icon" /> Weather Conditions</div>
          {weather.length === 0 && <div className="empty-state">No weather data</div>}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {weather.map((w, i) => (
              <div key={i} style={{
                display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                padding: '10px 14px', borderRadius: 10,
                background: 'var(--bg-glass)', border: '1px solid var(--border-color)',
              }}>
                <span style={{ fontWeight: 600, fontSize: '0.9rem' }}>{w.city_name}</span>
                <div style={{ display: 'flex', gap: 12 }}>
                  <span className="weather-chip"><Thermometer size={13} /> {w.temperature}°C</span>
                  <span className="weather-chip"><Droplets size={13} /> {w.humidity}%</span>
                  <span className="weather-chip"><WindIcon size={13} /> {w.wind_speed} km/h</span>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* City Average AQI Table */}
      <div className="glass-card" style={{ marginTop: 28 }}>
        <div className="section-title"><MapPin size={18} className="icon" /> City-wise Average AQI</div>
        <table className="data-table">
          <thead>
            <tr>
              <th>City</th><th>State</th><th>Avg AQI</th><th>Category</th><th>Stations</th>
            </tr>
          </thead>
          <tbody>
            {cityAvg.map(c => (
              <tr key={c.city_id}>
                <td style={{ fontWeight: 600, color: 'var(--text-primary)' }}>{c.city_name}</td>
                <td>{c.state}</td>
                <td style={{ fontWeight: 700, color: getAqiColor(c.avg_category) }}>{Math.round(Number(c.avg_aqi))}</td>
                <td><span className={getAqiBadgeClass(c.avg_category)}>{c.avg_category}</span></td>
                <td>{c.station_count}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
