export const PERMISSIONS = {
  DASHBOARD_VIEW: 'dashboard.view',
  PROFILE_VIEW: 'profile.view',
  HISTORY_VIEW: 'history.view',
  EVALUATION_VIEW: 'evaluation.view',
  PROJECT_VIEW: 'project.view',
  PROJECT_CREATE: 'project.create',
  PROJECT_DELETE: 'project.delete',
  ASSIGNMENT_MANAGE: 'assignment.manage',
  ASSIGNMENT_DELETE: 'assignment.delete',
  PERMISSION_MANAGE: 'permission.manage',
}

export const ROOT_MANAGER_EMAIL = 'manager@dbproject.local'

export const PERMISSION_GROUPS = [
  {
    label: '기본 메뉴',
    items: [
      { value: PERMISSIONS.DASHBOARD_VIEW, label: '대시보드', description: '업무 요약 화면을 봅니다.' },
      { value: PERMISSIONS.PROFILE_VIEW, label: '내 정보', description: '본인의 계정 정보를 봅니다.' },
      { value: PERMISSIONS.HISTORY_VIEW, label: '내 참여 이력', description: '본인의 프로젝트 참여 이력을 봅니다.' },
      { value: PERMISSIONS.EVALUATION_VIEW, label: '내 평가', description: '본인이 작성한 평가를 봅니다.' },
    ],
  },
  {
    label: '프로젝트 관리',
    items: [
      { value: PERMISSIONS.PROJECT_VIEW, label: '프로젝트 조회', description: '프로젝트 목록과 상세 정보를 봅니다.' },
      { value: PERMISSIONS.PROJECT_CREATE, label: '프로젝트 등록', description: '새 프로젝트를 등록합니다.' },
      { value: PERMISSIONS.PROJECT_DELETE, label: '프로젝트 삭제', description: '프로젝트 삭제 버튼을 사용합니다.' },
      { value: PERMISSIONS.ASSIGNMENT_MANAGE, label: '인력 배정 관리', description: '프로젝트에 참여 인력을 배정합니다.' },
      { value: PERMISSIONS.ASSIGNMENT_DELETE, label: '투입 정보 삭제', description: '등록된 인력 배정의 삭제 버튼을 사용합니다.' },
    ],
  },
  {
    label: '시스템 관리',
    items: [
      { value: PERMISSIONS.PERMISSION_MANAGE, label: '계정별 권한 관리', description: '다른 계정이 사용할 메뉴를 설정합니다.' },
    ],
  },
]

const STORAGE_KEY = 'db-project-demo-permissions'
const permissionValues = new Set(Object.values(PERMISSIONS))

export const DEFAULT_MANAGER_PERMISSIONS = Object.values(PERMISSIONS)
export const DEFAULT_EMPLOYEE_PERMISSIONS = [
  PERMISSIONS.DASHBOARD_VIEW,
  PERMISSIONS.PROFILE_VIEW,
  PERMISSIONS.HISTORY_VIEW,
  PERMISSIONS.EVALUATION_VIEW,
]

function sanitizePermissions(permissions) {
  return [...new Set(Array.isArray(permissions) ? permissions.filter((item) => permissionValues.has(item)) : [])]
}

export function getDefaultPermissions(user) {
  return user.authLevel === '경영진'
    ? [...DEFAULT_MANAGER_PERMISSIONS]
    : [...DEFAULT_EMPLOYEE_PERMISSIONS]
}

export function loadPermissionAssignments() {
  try {
    const stored = JSON.parse(localStorage.getItem(STORAGE_KEY))
    if (!stored || typeof stored !== 'object' || Array.isArray(stored)) return {}
    return Object.fromEntries(Object.entries(stored).map(([email, permissions]) => [email, sanitizePermissions(permissions)]))
  } catch {
    return {}
  }
}

export function getUserPermissions(user, assignments) {
  const assigned = Object.hasOwn(assignments, user.email)
    ? sanitizePermissions(assignments[user.email])
    : getDefaultPermissions(user)

  if (user.email === ROOT_MANAGER_EMAIL && !assigned.includes(PERMISSIONS.PERMISSION_MANAGE)) {
    return [...assigned, PERMISSIONS.PERMISSION_MANAGE]
  }
  return assigned
}

export function updatePermissionAssignments(assignments, user, permissions) {
  const nextPermissions = sanitizePermissions(permissions)
  if (user.email === ROOT_MANAGER_EMAIL && !nextPermissions.includes(PERMISSIONS.PERMISSION_MANAGE)) {
    nextPermissions.push(PERMISSIONS.PERMISSION_MANAGE)
  }
  const updated = { ...assignments, [user.email]: nextPermissions }
  try { localStorage.setItem(STORAGE_KEY, JSON.stringify(updated)) } catch { /* Storage may be disabled. */ }
  return updated
}

export function hasPermission(permissions, permission) {
  return permissions.includes(permission)
}

export function getFirstAllowedPath(permissions) {
  const destinations = [
    [PERMISSIONS.DASHBOARD_VIEW, '/dashboard'],
    [PERMISSIONS.PROFILE_VIEW, '/me'],
    [PERMISSIONS.HISTORY_VIEW, '/me/history'],
    [PERMISSIONS.EVALUATION_VIEW, '/evaluations/me'],
    [PERMISSIONS.PROJECT_VIEW, '/projects'],
    [PERMISSIONS.PROJECT_CREATE, '/projects/new'],
    [PERMISSIONS.PERMISSION_MANAGE, '/admin/permissions'],
  ]
  return destinations.find(([permission]) => hasPermission(permissions, permission))?.[1] ?? '/forbidden'
}
