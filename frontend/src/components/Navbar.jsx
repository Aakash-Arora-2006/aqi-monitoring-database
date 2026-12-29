import { NavLink } from 'react-router-dom'
import { Wind, LayoutDashboard, PenLine, FileBarChart } from 'lucide-react'

export default function Navbar() {
  return (
    <nav className="navbar">
      <NavLink to="/" className="navbar-brand">
        <Wind size={22} className="icon" />
        AQI Monitor
      </NavLink>
      <div className="navbar-links">
        <NavLink to="/" end className={({ isActive }) => isActive ? 'active' : ''}>
          <LayoutDashboard size={15} style={{ marginRight: 4, verticalAlign: -2 }} />
          Dashboard
        </NavLink>
        <NavLink to="/data-entry" className={({ isActive }) => isActive ? 'active' : ''}>
          <PenLine size={15} style={{ marginRight: 4, verticalAlign: -2 }} />
          Data Entry
        </NavLink>
        <NavLink to="/reports" className={({ isActive }) => isActive ? 'active' : ''}>
          <FileBarChart size={15} style={{ marginRight: 4, verticalAlign: -2 }} />
          Reports
        </NavLink>
      </div>
    </nav>
  )
}
