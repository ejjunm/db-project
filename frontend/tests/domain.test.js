import { test } from 'node:test'
import assert from 'node:assert/strict'
import { assignmentError, passwordError, projectError } from '../src/services/domain.js'
import { getUserPermissions, PERMISSIONS } from '../src/services/permissions.js'
const project = { startDate: '2026-01-01', endDate: '2026-12-31', actualEndDate: '2026-10-31' }
const employee = { employeeId: '20260001', hireDate: '2026-02-01', jobGroup: '개발', employmentStatus: '재직' }
const value = { employeeId: employee.employeeId, role: '프로그래머', assignStartDate: '2026-03-01', assignEndDate: '2026-04-30' }
test('same employee and role may return in a separate period; inclusive overlap is rejected', () => {
  assert.equal(assignmentError(value, project, employee, [{ ...value, assignStartDate: '2026-02-01', assignEndDate: '2026-02-28' }]), '')
  assert.match(assignmentError(value, project, employee, [{ ...value, assignStartDate: '2026-02-01', assignEndDate: '2026-03-01' }]), /겹칩니다/)
})
test('assignment observes actual end, hire date, active developer and single PM rules', () => {
  assert.match(assignmentError({ ...value, assignEndDate: '2026-11-01' }, project, employee, []), /실제 종료일/)
  assert.match(assignmentError({ ...value, assignStartDate: '2026-01-15' }, project, employee, []), /입사일/)
  for (const change of [{ jobGroup: '마케팅' }, { employmentStatus: '퇴직' }]) assert.ok(assignmentError(value, project, { ...employee, ...change }, []))
  assert.match(assignmentError({ ...value, role: 'PM' }, project, employee, [{ ...value, role: 'PM', employeeId: '20260002' }]), /다른 PM/)
  assert.ok(assignmentError({ ...value, role: 'QA' }, project, employee, []))
})
test('project names cannot be whitespace and periods must be ordered', () => {
  assert.ok(projectError({ projectName: '   ', startDate: '2026-01-01', endDate: '2026-02-01' }))
  assert.ok(projectError({ projectName: 'Test', startDate: '2026-02-01', endDate: '2026-01-01' }))
})
test('password policy matches server constraints', () => {
  assert.equal(passwordError('Example123!'), '')
  for (const invalid of ['aaaaaaaa', '12345678', 'abcdefgh!', 'Ab1!', 'Abc 123!', 'Aa1!' + 'x'.repeat(61)]) assert.ok(passwordError(invalid))
})
test('manager access derives from server authLevel, ignoring arbitrary client permissions', () => {
  assert.equal(getUserPermissions({ authLevel: '일반직원', permissions: [PERMISSIONS.PROJECT_CREATE] }).includes(PERMISSIONS.PROJECT_CREATE), false)
  assert.ok(getUserPermissions({ authLevel: '경영진' }).includes(PERMISSIONS.PROJECT_CREATE))
})
test('HR adds people work to employee features but not projects, staffing by date or evaluation delete', () => {
  const hr = getUserPermissions({ authLevel: '인사관리' })
  for (const allowed of [PERMISSIONS.EVALUATION_CREATE, PERMISSIONS.EMPLOYEE_REGISTER, PERMISSIONS.PERMISSION_MANAGE, PERMISSIONS.SKILL_MANAGE, PERMISSIONS.EVALUATION_REPORT, PERMISSIONS.INCENTIVE_VIEW]) assert.ok(hr.includes(allowed), allowed)
  for (const denied of [PERMISSIONS.PROJECT_VIEW, PERMISSIONS.CUSTOMER_MANAGE, PERMISSIONS.HISTORY_BY_DATE, PERMISSIONS.EVALUATION_DELETE]) assert.equal(hr.includes(denied), false, denied)
  assert.deepEqual(getUserPermissions({ authLevel: '경영진' }), Object.values(PERMISSIONS))
})
