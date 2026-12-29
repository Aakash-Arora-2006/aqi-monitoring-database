import { useState, useEffect } from 'react'
import { api } from '../api'
import { getAqiBadgeClass, getAqiColor } from '../utils'
import { Send, CheckCircle, XCircle, Beaker } from 'lucide-react'

export default function DataEntry() {
  const [stations, setStations] = useState([])
  const [pollutants, setPollutants] = useState([])
  const [loading, setLoading] = useState(true)
  const [submitting, setSubmitting] = useState(false)
  const [toast, setToast] = useState(null)
  const [result, setResult] = useState(null)
  const [form, setForm] = useState({
    station_id: '', pollutant_id: '', reading_value: '', data_quality: 'Good',
  })

  useEffect(() => {
    api.getStationsPollutants()
      .then(d => { setStations(d.stations); setPollutants(d.pollutants); })
      .catch(e => setToast({ type: 'error', msg: e.message }))
      .finally(() => setLoading(false))
  }, [])

  const handleChange = (e) => {
    setForm(f => ({ ...f, [e.target.name]: e.target.value }))
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!form.station_id || !form.pollutant_id || !form.reading_value) {
      setToast({ type: 'error', msg: 'Please fill all required fields.' })
      return
    }
    setSubmitting(true)
    setResult(null)
    try {
      const res = await api.submitReading({
        station_id: Number(form.station_id),
        pollutant_id: Number(form.pollutant_id),
        reading_value: Number(form.reading_value),
        data_quality: form.data_quality,
      })
      setResult(res.result)
      setToast({ type: 'success', msg: 'Reading submitted! AQI computed by stored procedure.' })
      setForm({ station_id: '', pollutant_id: '', reading_value: '', data_quality: 'Good' })
    } catch (err) {
      setToast({ type: 'error', msg: err.message })
    } finally {
      setSubmitting(false)
    }
  }

  if (loading) return <div className="loading-container"><div className="spinner" /><p>Loading form data...</p></div>

  return (
    <div className="page">
      <div className="page-header">
        <h1>Data Entry</h1>
        <p>Submit new pollutant readings — AQI is computed automatically by the database</p>
      </div>

      {toast && (
        <div className={`toast toast-${toast.type}`}>
          {toast.type === 'success' ? <CheckCircle size={16} style={{ verticalAlign: -3 }} /> : <XCircle size={16} style={{ verticalAlign: -3 }} />}
          {' '}{toast.msg}
        </div>
      )}

      <div className="grid-2">
        {/* Form */}
        <div className="glass-card">
          <div className="section-title"><Beaker size={18} className="icon" /> New Reading</div>
          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label>Station *</label>
              <select name="station_id" value={form.station_id} onChange={handleChange} className="form-control" required>
                <option value="">Select station...</option>
                {stations.map(s => (
                  <option key={s.station_id} value={s.station_id}>{s.station_name} — {s.city_name}</option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Pollutant *</label>
              <select name="pollutant_id" value={form.pollutant_id} onChange={handleChange} className="form-control" required>
                <option value="">Select pollutant...</option>
                {pollutants.map(p => (
                  <option key={p.pollutant_id} value={p.pollutant_id}>{p.pollutant_name} ({p.chemical_formula}) — {p.unit}</option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Reading Value *</label>
              <input type="number" name="reading_value" value={form.reading_value} onChange={handleChange}
                className="form-control" placeholder="e.g. 185.40" step="0.01" min="0" required />
            </div>
            <div className="form-group">
              <label>Data Quality</label>
              <select name="data_quality" value={form.data_quality} onChange={handleChange} className="form-control">
                <option value="Good">Good</option>
                <option value="Moderate">Moderate</option>
                <option value="Poor">Poor</option>
                <option value="Invalid">Invalid</option>
              </select>
            </div>
            <button type="submit" className="btn btn-primary" disabled={submitting} style={{ width: '100%' }}>
              <Send size={16} /> {submitting ? 'Submitting...' : 'Submit Reading'}
            </button>
          </form>
        </div>

        {/* Result */}
        <div>
          <div className="glass-card" style={{ marginBottom: 20 }}>
            <div className="section-title" style={{ marginBottom: 12 }}>How It Works</div>
            <div style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', lineHeight: 1.7 }}>
              <p><strong>1.</strong> You submit a reading via this form.</p>
              <p><strong>2.</strong> Backend calls <code style={{ color: 'var(--accent)' }}>insert_reading_and_compute()</code> stored procedure.</p>
              <p><strong>3.</strong> The procedure inserts the reading, then calls <code style={{ color: 'var(--accent)' }}>calculate_aqi()</code> function.</p>
              <p><strong>4.</strong> AQI is stored in <code style={{ color: 'var(--accent)' }}>AQI_History</code> table.</p>
              <p><strong>5.</strong> The <code style={{ color: 'var(--accent)' }}>AFTER INSERT</code> trigger on Reading adds one alert to <code style={{ color: 'var(--accent)' }}>Alert_Log</code> if the pollutant's AQI is above 100.</p>
              <p style={{ marginTop: 8, color: 'var(--text-muted)', fontStyle: 'italic' }}>All logic runs inside MySQL. Backend is a thin pass-through layer.</p>
            </div>
          </div>

          {result && (
            <div className="glass-card">
              <div className="section-title">Computed Result</div>
              <div style={{ textAlign: 'center', padding: 20 }}>
                <div style={{ fontSize: '3rem', fontWeight: 900, color: getAqiColor(result.aqi_category) }}>
                  {Math.round(Number(result.computed_aqi))}
                </div>
                <span className={getAqiBadgeClass(result.aqi_category)} style={{ fontSize: '0.85rem', padding: '6px 16px' }}>
                  {result.aqi_category}
                </span>
                <div style={{ marginTop: 12, color: 'var(--text-muted)', fontSize: '0.8rem' }}>
                  Dominant Pollutant: <strong style={{ color: 'var(--text-secondary)' }}>{result.dominant_pollutant}</strong>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
