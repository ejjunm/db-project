import { test } from 'node:test'
import assert from 'node:assert/strict'
import { assignmentPeriodError, projectUpdateError, suspensionError } from '../src/services/projectActions.js'

const project = { projectName: '기존 프로젝트', customerId: 1, startDate: '2026-01-01', endDate: '2026-12-31', actualEndDate: '2026-10-31', suspendDate: '2026-10-31', hasEvaluation: false }
const assignment = { assignmentId: 1, employeeId: '20250001', role: '프로그래머', assignStartDate: '2026-03-01', assignEndDate: '2026-06-30' }
const employee = { hireDate: '2026-02-01', employmentStatus: '퇴직' }

test('project with evaluations can change name while preserving dates; suspension must remain within edited period', () => {
  const evaluated = { ...project, hasEvaluation: true }
  const value = { projectName: '수정된 이름', customerId: 1, startDate: project.startDate, endDate: project.endDate }
  assert.equal(projectUpdateError(value, evaluated), '')
  assert.match(projectUpdateError({ ...value, endDate: '2027-01-31' }, evaluated), /평가/)
  assert.match(projectUpdateError({ ...value, endDate: '2026-09-30' }, project), /중단일/)
})

test('suspension rejects a past date, accepts inclusive boundaries and blocks evaluated projects', () => {
  assert.match(suspensionError('2026-05-31', project, '2026-06-01'), /오늘/)
  assert.equal(suspensionError('2026-06-01', project, '2026-06-01'), '')
  assert.equal(suspensionError(project.endDate, project, '2026-06-01'), '')
  assert.match(suspensionError('2027-01-01', project, '2026-06-01'), /사이/)
  assert.match(suspensionError('2026-06-01', { ...project, hasEvaluation: true }, '2026-06-01'), /평가/)
})

test('period edit preserves started date and permits historical retired employees while excluding its own row from overlap', () => {
  const body = { assignStartDate: assignment.assignStartDate, assignEndDate: '2026-07-31' }
  assert.equal(assignmentPeriodError(body, assignment, project, employee, '2026-03-01', [assignment]), '')
  assert.match(assignmentPeriodError({ ...body, assignStartDate: '2026-03-02' }, assignment, project, employee, '2026-03-01', [assignment]), /시작일/)
  assert.equal(assignmentPeriodError({ ...body, assignStartDate: '2026-03-02' }, assignment, project, employee, '2026-02-28', [assignment]), '')
})

test('period edit checks another assignment inclusive overlap, hire date and actual end boundary', () => {
  const body = { assignStartDate: assignment.assignStartDate, assignEndDate: '2026-07-31' }
  const next = { ...assignment, assignmentId: 2, assignStartDate: '2026-07-31', assignEndDate: '2026-08-31' }
  assert.match(assignmentPeriodError(body, assignment, project, employee, '2026-02-28', [assignment, next]), /겹칩니다/)
  assert.match(assignmentPeriodError({ ...body, assignStartDate: '2026-01-31' }, assignment, project, employee, '2026-02-28', []), /입사일/)
  assert.match(assignmentPeriodError({ ...body, assignEndDate: '2026-11-01' }, assignment, project, employee, '2026-02-28', []), /실제 종료일/)
})
