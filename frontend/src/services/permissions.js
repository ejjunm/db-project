import { AUTH_LEVELS } from './auth.js'

export const PERMISSIONS = {
  DASHBOARD_VIEW: 'dashboard.view', PROFILE_VIEW: 'profile.view', HISTORY_VIEW: 'history.view',
  EVALUATION_VIEW: 'evaluation.view', PROJECT_VIEW: 'project.view', PROJECT_CREATE: 'project.create',
  PROJECT_DELETE: 'project.delete', ASSIGNMENT_MANAGE: 'assignment.manage', ASSIGNMENT_DELETE: 'assignment.delete',
  PERMISSION_MANAGE: 'permission.manage', EMPLOYEE_REGISTER: 'employee.register', SKILL_MANAGE: 'skill.manage',
  CUSTOMER_MANAGE: 'customer.manage', EVALUATION_CREATE: 'evaluation.create', EVALUATION_DELETE: 'evaluation.delete',
  EVALUATION_REPORT: 'evaluation.report', HISTORY_MANAGE: 'history.manage', HISTORY_BY_DATE: 'history.byDate',
  INCENTIVE_VIEW: 'incentive.view',
}

const EMPLOYEE = [PERMISSIONS.DASHBOARD_VIEW, PERMISSIONS.PROFILE_VIEW, PERMISSIONS.HISTORY_VIEW,
  PERMISSIONS.EVALUATION_VIEW, PERMISSIONS.EVALUATION_CREATE]
// HR = everything an employee has, plus people work: issuing employee numbers, HR records, the skill catalog,
// and the evaluation/incentive data used for appraisal and pay. Projects, staffing and customers stay with executives.
const HR = [...EMPLOYEE, PERMISSIONS.EMPLOYEE_REGISTER, PERMISSIONS.PERMISSION_MANAGE, PERMISSIONS.SKILL_MANAGE,
  PERMISSIONS.HISTORY_MANAGE, PERMISSIONS.EVALUATION_REPORT, PERMISSIONS.INCENTIVE_VIEW]

export function getUserPermissions(user) {
  if (user.authLevel === AUTH_LEVELS.MANAGER) return Object.values(PERMISSIONS)
  if (user.authLevel === AUTH_LEVELS.HR) return HR
  return EMPLOYEE
}
export const hasPermission = (permissions, permission) => permissions.includes(permission)
export const getFirstAllowedPath = () => '/dashboard'
