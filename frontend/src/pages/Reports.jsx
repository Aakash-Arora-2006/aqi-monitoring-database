import { useState, useEffect } from 'react'
import { api } from '../api'
import { getAqiBadgeClass, getAqiColor, formatDate, formatDateTime } from '../utils'
import { FileBarChart, Heart, ClipboardList, Download } from 'lucide-react'

export default function Reports() {
  const [data, setData] = useState(null)
  const [cities, setCities] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [activeTab, setActiveTab] = useState('history')
  const [genCity, setGenCity] = useState('')
  const [genResult, setGenResult] = useState(null)
  const [generating, setGenerating] = useState(false)

  useEffect(() => {
    Promise.all([api.getReports(), api.getCities()])
      .then(([reports, c]) => { setData(reports); setCities(c); })
      .catch(e => setError(e.message))
      .finally(() => setLoading(false))
  }, [])

  const handleGenerate = async () => {
    if (!genCity) return
    setGenerating(true)
    try {
      const res = await api.generateReport({ city_id: Number(genCity) })
      setGenResult(res.report)
      setData(await api.getReports()) // so the new report appears in the Report Log tab
    } catch (e) {
      setError(e.message)
    } finally {
      setGenerating(false)
    }
  }

  if (loading) return <div className="loading-container"><div className="spinner" /><p>Loading reports...</p></div>
  if (error) return <div className="page"><div className="toast toast-error">⚠️ {error}</div></div>

  const { aqiHistory = [], reportLog = [], advisories = [] } = data || {}

  return (
    <div className="page">
      <div className="page-header">
        <h1>Reports & Analytics</h1>
        <p>AQI history, health advisories, and cursor-based city reports</p>
      </div>

      <div className="tabs">
        {[
          { id: 'history', label: 'AQI History', icon: <FileBarChart size={14} /> },
          { id: 'generate', label: 'Generate Report', icon: <Download size={14} /> },
          { id: 'advisories', label: 'Health Advisories', icon: <Heart size={14} /> },
          { id: 'log', label: 'Report Log', icon: <ClipboardList size={14} /> },
        ].map(t => (
          <button key={t.id} className={`tab-btn ${activeTab === t.id ? 'active' : ''}`} onClick={() => setActiveTab(t.id)}>
            {t.icon} {t.label}
          </button>
        ))}
      </div>

      {/* AQI History Tab */}
      {activeTab === 'history' && (
        <div className="glass-card">
          <table className="data-table">
            <thead>
              <tr><th>Station</th><th>City</th><th>AQI</th><th>Category</th><th>Dominant</th><th>Date</th></tr>
            </thead>
            <tbody>
              {aqiHistory.map(r => (
                <tr key={r.aqi_id}>
                  <td style={{ fontWeight: 600, color: 'var(--text-primary)' }}>{r.station_name}</td>
                  <td>{r.city_name}</td>
                  <td style={{ fontWeight: 700, color: getAqiColor(r.aqi_category) }}>{Math.round(Number(r.aqi_value))}</td>
                  <td><span className={getAqiBadgeClass(r.aqi_category)}>{r.aqi_category}</span></td>
                  <td>{r.dominant_pollutant}</td>
                  <td>{formatDate(r.record_date)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          {aqiHistory.length === 0 && <div className="empty-state">No AQI history records found</div>}
        </div>
      )}

      {/* Generate Report Tab (uses CURSOR-based procedure) */}
      {activeTab === 'generate' && (
        <div>
          <div className="glass-card" style={{ marginBottom: 20 }}>
            <div className="section-title"><Download size={18} className="icon" /> Generate City Report</div>
            <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', marginBottom: 16 }}>
              This calls the <code style={{ color: 'var(--accent)' }}>generate_city_report()</code> procedure which uses a <strong>CURSOR</strong> to iterate through all stations in the selected city and aggregate data.
            </p>
            <div style={{ display: 'flex', gap: 12, alignItems: 'flex-end' }}>
              <div className="form-group" style={{ flex: 1, marginBottom: 0 }}>
                <label>Select City</label>
                <select value={genCity} onChange={e => setGenCity(e.target.value)} className="form-control">
                  <option value="">Choose a city...</option>
                  {cities.map(c => <option key={c.city_id} value={c.city_id}>{c.city_name}, {c.state}</option>)}
                </select>
              </div>
              <button className="btn btn-primary" onClick={handleGenerate} disabled={!genCity || generating} style={{ height: 46 }}>
                <Download size={16} /> {generating ? 'Generating...' : 'Generate'}
              </button>
            </div>
          </div>

          {genResult && genResult.length > 0 && (
            <div className="glass-card">
              <div className="section-title">Generated Report (Cursor-based)</div>
              <table className="data-table">
                <thead>
                  <tr><th>Station</th><th>AQI</th><th>Category</th><th>Dominant</th><th>Readings</th><th>Avg PM2.5</th><th>Avg PM10</th><th>Max PM2.5</th><th>Max PM10</th></tr>
                </thead>
                <tbody>
                  {genResult.map((r, i) => (
                    <tr key={i}>
                      <td style={{ fontWeight: 600, color: 'var(--text-primary)' }}>{r.station_name}</td>
                      <td style={{ fontWeight: 700, color: getAqiColor(r.aqi_category) }}>{Math.round(Number(r.latest_aqi))}</td>
                      <td><span className={getAqiBadgeClass(r.aqi_category)}>{r.aqi_category}</span></td>
                      <td>{r.dominant_pollutant}</td>
                      <td>{r.total_readings}</td>
                      <td>{Number(r.avg_pm25).toFixed(1)}</td>
                      <td>{Number(r.avg_pm10).toFixed(1)}</td>
                      <td>{Number(r.max_pm25).toFixed(1)}</td>
                      <td>{Number(r.max_pm10).toFixed(1)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
          {genResult && genResult.length === 0 && (
            <div className="glass-card"><div className="empty-state">No data for today. Submit readings first.</div></div>
          )}
        </div>
      )}

      {/* Health Advisories Tab */}
      {activeTab === 'advisories' && (
        <div className="grid-2">
          {advisories.map(a => (
            <div className="glass-card" key={a.advisory_id} style={{ borderLeft: `3px solid ${getAqiColor(a.aqi_category)}` }}>
              <span className={getAqiBadgeClass(a.aqi_category)} style={{ marginBottom: 12, display: 'inline-block' }}>{a.aqi_category}</span>
              <div style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', lineHeight: 1.6 }}>
                <p><strong>General:</strong> {a.general_message}</p>
                <p style={{ marginTop: 8 }}><strong>Sensitive Groups:</strong> {a.sensitive_group_message}</p>
                <p style={{ marginTop: 8 }}><strong>Outdoor:</strong> {a.outdoor_guidance}</p>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Report Log Tab */}
      {activeTab === 'log' && (
        <div className="glass-card">
          <table className="data-table">
            <thead>
              <tr><th>ID</th><th>User</th><th>Type</th><th>Parameters</th><th>Generated At</th><th>Status</th></tr>
            </thead>
            <tbody>
              {reportLog.map(r => (
                <tr key={r.report_id}>
                  <td>{r.report_id}</td>
                  <td style={{ fontWeight: 600, color: 'var(--text-primary)' }}>{r.username}</td>
                  <td>{r.report_type}</td>
                  <td style={{ fontSize: '0.75rem', fontFamily: 'monospace' }}>{r.parameters}</td>
                  <td>{formatDateTime(r.generated_at)}</td>
                  <td><span style={{
                    padding: '3px 10px', borderRadius: 12, fontSize: '0.7rem', fontWeight: 600,
                    background: r.status === 'Completed' ? 'rgba(34,197,94,0.15)' : 'rgba(234,179,8,0.15)',
                    color: r.status === 'Completed' ? '#22c55e' : '#eab308',
                  }}>{r.status}</span></td>
                </tr>
              ))}
            </tbody>
          </table>
          {reportLog.length === 0 && <div className="empty-state">No reports generated yet</div>}
        </div>
      )}
    </div>
  )
}
