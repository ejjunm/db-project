export const PERMISSIONS = {
  DASHBOARD_VIEW: 'dashboard.view', PROFILE_VIEW: 'profile.view', HISTORY_VIEW: 'history.view',
  EVALUATION_VIEW: 'evaluation.view', PROJECT_VIEW: 'project.view', PROJECT_CREATE: 'project.create',
  PROJECT_DELETE: 'project.delete', ASSIGNMENT_MANAGE: 'assignment.manage', ASSIGNMENT_DELETE: 'assignment.delete',
  PERMISSION_MANAGE: 'permission.manage',
  CUSTOMER_MANAGE: 'customer.manage', EVALUATION_CREATE: 'evaluation.create',
  EVALUATION_REPORT: 'evaluation.report', HISTORY_MANAGE: 'history.manage', INCENTIVE_VIEW: 'incentive.view',
}
export function getUserPermissions(user) {
  return user.authLevel === '경영진' ? Object.values(PERMISSIONS)
    : [PERMISSIONS.DASHBOARD_VIEW, PERMISSIONS.PROFILE_VIEW, PERMISSIONS.HISTORY_VIEW, PERMISSIONS.EVALUATION_VIEW, PERMISSIONS.EVALUATION_CREATE]
}
export const hasPermission = (permissions, permission) => permissions.includes(permission)
export const getFirstAllowedPath = () => '/dashboard'
