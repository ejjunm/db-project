import { PERMISSIONS } from './permissions.js'

// Sidebar groups. Create/edit screens are reached from buttons on their list page,
// so `match` keeps the parent menu highlighted on those child routes.
// The groups are the same for every role; each role only sees the items it may use.
export const MENU_GROUPS = [
  { label: '홈', items: [
    { to: '/dashboard', label: '대시보드', icon: 'dashboard', permission: PERMISSIONS.DASHBOARD_VIEW },
  ] },
  { label: '내 업무', items: [
    { to: '/me', label: '내 정보·경력', icon: 'user', permission: PERMISSIONS.PROFILE_VIEW, end: true },
    { to: '/me/history', label: '내 참여 이력', icon: 'history', permission: PERMISSIONS.HISTORY_VIEW },
    { to: '/evaluations/new', label: '평가 작성', icon: 'pen', permission: PERMISSIONS.EVALUATION_CREATE },
    { to: '/evaluations/me', label: '내가 작성한 평가', icon: 'clipboard', permission: PERMISSIONS.EVALUATION_VIEW },
  ] },
  { label: '프로젝트', items: [
    { to: '/projects', label: '프로젝트 관리', icon: 'folder', permission: PERMISSIONS.PROJECT_VIEW },
    { to: '/customers', label: '고객사·담당자', icon: 'building', permission: PERMISSIONS.CUSTOMER_MANAGE },
  ] },
  { label: '인력', items: [
    { to: '/admin/employees/new', label: '직원 등록', icon: 'badge', permission: PERMISSIONS.EMPLOYEE_REGISTER },
    { to: '/admin/permissions', label: '직원 검색·권한', icon: 'users', permission: PERMISSIONS.PERMISSION_MANAGE },
    { to: '/admin/skills', label: '기술 관리', icon: 'tag', permission: PERMISSIONS.SKILL_MANAGE },
    { to: '/admin/history', label: '투입 이력 조회', icon: 'calendar', permission: PERMISSIONS.HISTORY_MANAGE },
  ] },
  { label: '평가·보고', items: [
    { to: '/evaluations/results', label: '평가 결과', icon: 'chart', permission: PERMISSIONS.EVALUATION_REPORT },
    { to: '/admin/incentive', label: '인센티브 기초자료', icon: 'wallet', permission: PERMISSIONS.INCENTIVE_VIEW },
  ] },
]

export function visibleMenu(permissions) {
  return MENU_GROUPS
    .map((group) => ({ ...group, items: group.items.filter((item) => permissions.includes(item.permission)) }))
    .filter((group) => group.items.length)
}

export function currentSection(pathname) {
  for (const group of MENU_GROUPS) {
    const item = group.items.find((entry) => (entry.end ? pathname === entry.to : pathname === entry.to || pathname.startsWith(`${entry.to}/`)))
    if (item) return { group: group.label, label: item.label }
  }
  return null
}
