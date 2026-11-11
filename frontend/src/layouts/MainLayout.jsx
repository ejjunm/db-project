import { NavLink, Outlet } from 'react-router'
import { AUTH_LEVELS } from '../services/auth'
import { getFirstAllowedPath, hasPermission, PERMISSIONS } from '../services/permissions'

const menuItems = [
  { to: '/dashboard', label: '대시보드', icon: '◫', permission: PERMISSIONS.DASHBOARD_VIEW },
  { to: '/me', label: '내 정보', icon: '○', permission: PERMISSIONS.PROFILE_VIEW },
  { to: '/me/history', label: '내 참여 이력', icon: '↗', permission: PERMISSIONS.HISTORY_VIEW },
  { to: '/evaluations/me', label: '내 평가', icon: '✓', permission: PERMISSIONS.EVALUATION_VIEW },
  { to: '/evaluations/new', label: '평가 작성', icon: '✎', permission: PERMISSIONS.EVALUATION_CREATE },
  { to: '/evaluations/results', label: '평가 결과', icon: '▥', permission: PERMISSIONS.EVALUATION_REPORT },
  { to: '/projects', label: '프로젝트 목록', icon: '▤', permission: PERMISSIONS.PROJECT_VIEW },
  { to: '/projects/new', label: '프로젝트 생성', icon: '+', permission: PERMISSIONS.PROJECT_CREATE },
  { to: '/admin/permissions', label: '직원·권한 관리', icon: '⚙', permission: PERMISSIONS.PERMISSION_MANAGE },
  { to: '/customers', label: '고객사·담당자', icon: '▣', permission: PERMISSIONS.CUSTOMER_MANAGE },
  { to: '/admin/history', label: '직원 투입 이력', icon: '↗', permission: PERMISSIONS.HISTORY_MANAGE },
  { to: '/admin/incentive', label: '인센티브 기초자료', icon: '₩', permission: PERMISSIONS.INCENTIVE_VIEW },
]

export default function MainLayout({ user, permissions, onLogout }) {
  const menu = menuItems.filter((item) => hasPermission(permissions, item.permission))
  const homePath = getFirstAllowedPath(permissions)

  return (
    <div className="app-layout">
      <aside className="sidebar">
        <NavLink className="brand" to={homePath}><span className="brand-symbol">D</span><span>DB Project<span className="brand-caption">TEAM WORKSPACE</span></span></NavLink>
        <p className="menu-label">워크스페이스</p>
        <nav aria-label="주요 메뉴">{menu.map((item) => <NavLink key={item.to} to={item.to} end><span aria-hidden="true">{item.icon}</span>{item.label}</NavLink>)}</nav>
        <div className="sidebar-bottom"><span className="demo-badge">TEAM PROJECT</span><p>인력 · 프로젝트 관리</p></div>
      </aside>
      <div className="workspace">
        <header className="topbar"><span>팀 워크스페이스</span><div className="user-menu"><span className={`role-badge ${user.authLevel === AUTH_LEVELS.MANAGER ? 'manager' : ''}`}>{user.authLevel}</span><span className="user-avatar">{user.name.charAt(0).toUpperCase()}</span><span>{user.name}</span><button className="logout-button" onClick={onLogout}>로그아웃</button></div></header>
        <main className="main-content"><Outlet /></main>
      </div>
    </div>
  )
}
