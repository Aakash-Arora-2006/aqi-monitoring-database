const API_BASE = 'http://localhost:5000/api';

async function request(url, options = {}) {
  const res = await fetch(`${API_BASE}${url}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  if (!res.ok) {
    const err = await res.json().catch(() => ({ error: res.statusText }));
    throw new Error(err.error || 'Request failed');
  }
  return res.json();
}

export const api = {
  getDashboard: () => request('/dashboard'),
  getStationsPollutants: () => request('/stations-pollutants'),
  getCities: () => request('/cities'),
  submitReading: (data) => request('/readings', { method: 'POST', body: JSON.stringify(data) }),
  getAlerts: () => request('/alerts'),
  getReports: () => request('/reports'),
  generateReport: (data) => request('/reports/generate', { method: 'POST', body: JSON.stringify(data) }),
  getAdvisories: () => request('/advisories'),
};
