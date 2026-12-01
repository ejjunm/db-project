import { NavLink, Outlet, useLocation } from 'react-router'
import Icon from '../components/Icon'
import { AUTH_LEVELS, authLabel } from '../services/auth'
import { todaySeoul } from '../services/domain'
import { currentSection, visibleMenu } from '../services/navigation'
import { getFirstAllowedPath } from '../services/permissions'

export function BrandMark({ to, inverse = false }) {
  return <NavLink className={`brand ${inverse ? 'inverse' : ''}`} to={to} aria-label="프람트솔루션 홈">
    <span className="brand-word">PROMPT</span><span className="brand-caption">SOLUTION</span>
  </NavLink>
}

export default function MainLayout({ user, permissions, onLogout }) {
  const { pathname } = useLocation()
  const menu = visibleMenu(permissions)
  const section = currentSection(pathname)
  const roleClass = user.authLevel === AUTH_LEVELS.MANAGER ? 'manager' : user.authLevel === AUTH_LEVELS.HR ? 'hr' : ''

  return (
    <div className="app-layout">
      <aside className="sidebar">
        <BrandMark to={getFirstAllowedPath(permissions)} inverse />
        <nav aria-label="주요 메뉴">{menu.map((group) => <div className="nav-group" key={group.label}>
          <p className="menu-label">{group.label}</p>
          {group.items.map((item) => <NavLink key={item.to} to={item.to} end={item.end}><Icon name={item.icon} />{item.label}</NavLink>)}
        </div>)}</nav>
        <div className="sidebar-bottom"><strong>㈜프람트솔루션</strong><p>프로젝트·인력 관리 시스템</p></div>
      </aside>
      <div className="workspace">
        <header className="topbar">
          <div className="topbar-title">{section ? <><span>{section.group}</span><strong>{section.label}</strong></> : <strong>프람트솔루션</strong>}</div>
          <div className="user-menu">
            <span className="today">기준일 {todaySeoul()}</span>
            <span className={`role-badge ${roleClass}`}>{authLabel(user.authLevel)}</span>
            <span className="user-avatar" aria-hidden="true">{user.name.charAt(0)}</span>
            <span className="user-name">{user.name}</span>
            <button className="logout-button" onClick={onLogout}><Icon name="logout" />로그아웃</button>
          </div>
        </header>
        <main className="main-content"><Outlet /></main>
      </div>
    </div>
  )
}
