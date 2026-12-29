export function getAqiClass(category) {
  if (!category) return 'aqi-good';
  const c = category.toLowerCase().replace(/[\s_]/g, '');
  if (c === 'good') return 'aqi-good';
  if (c === 'satisfactory') return 'aqi-satisfactory';
  if (c === 'moderate') return 'aqi-moderate';
  if (c === 'poor') return 'aqi-poor';
  if (c === 'verypoor') return 'aqi-verypoor';
  if (c === 'severe') return 'aqi-severe';
  return 'aqi-moderate';
}

export function getAqiBadgeClass(category) {
  return 'aqi-badge aqi-badge-' + getAqiClass(category).replace('aqi-', '');
}

export function getAqiColor(category) {
  const map = {
    'Good': '#22c55e', 'Satisfactory': '#84cc16', 'Moderate': '#eab308',
    'Poor': '#f97316', 'Very Poor': '#ef4444', 'Severe': '#991b1b',
  };
  return map[category] || '#eab308';
}

export function getSeverityClass(severity) {
  return (severity || 'low').toLowerCase();
}

export function formatDate(d) {
  if (!d) return '';
  return new Date(d).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}

export function formatDateTime(d) {
  if (!d) return '';
  return new Date(d).toLocaleString('en-IN', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' });
}
