import { test } from 'node:test'
import assert from 'node:assert/strict'
import { activeDevelopers, addDays, endingSoon, releasingDevelopers, headcount, idleDevelopers, periodProgress, projectStaffing, roleCounts, splitHistory, staffingLabel } from '../src/services/dashboard.js'

const row = (assignmentId, employeeId, employeeName, projectId, role, assignStartDate = '2026-01-01', assignEndDate = '2026-12-31') =>
  ({ assignmentId, employeeId, employeeName, projectId, projectName: projectId, role, assignStartDate, assignEndDate })

test('progress counts both end dates and stays within 0–100', () => {
  assert.equal(periodProgress('2026-01-01', '2026-01-10', '2026-01-05'), 50)
  assert.equal(periodProgress('2026-01-01', '2026-01-10', '2025-12-01'), 0)
  assert.equal(periodProgress('2026-01-01', '2026-01-10', '2026-03-01'), 100)
  assert.equal(addDays('2026-12-31', 1), '2027-01-01')
})

test('an employee with two roles counts once in headcount and once per project, PM first', () => {
  const rows = [row(1, 'A', '가', 'P1', '프로그래머'), row(2, 'A', '가', 'P1', '테스터'), row(3, 'B', '나', 'P1', 'PM'), row(4, 'C', '다', 'P2', 'PL')]
  assert.equal(headcount(rows), 3)
  const staffing = projectStaffing([
    { projectId: 'P1', status: 'IN_PROGRESS' }, { projectId: 'P2', status: 'IN_PROGRESS' },
    { projectId: 'P3', status: 'IN_PROGRESS' }, { projectId: 'P4', status: 'COMPLETED' },
  ], rows)
  assert.deepEqual(staffing.map((item) => [item.project.projectId, item.members.length]), [['P1', 2], ['P2', 1], ['P3', 0]])
  assert.equal(staffing[0].members[0].employeeId, 'B')
  assert.deepEqual(staffing[0].members[1].assignments.map((item) => item.role), ['프로그래머', '테스터'])
  assert.equal(roleCounts(rows).find((item) => item.role === '프로그래머').count, 1)
})

test('role headcounts deduplicate employee IDs across projects and periods, independently per role', () => {
  const rows = [
    row(1, 'A', '동명이인', 'P1', '프로그래머'),
    row(2, 'A', '동명이인', 'P2', '프로그래머'),
    row(3, 'A', '동명이인', 'P1', '프로그래머', '2027-01-01', '2027-03-31'),
    row(4, 'A', '동명이인', 'P2', '테스터'),
    row(5, 'B', '동명이인', 'P3', '프로그래머'),
  ]
  assert.deepEqual(roleCounts(rows), [
    { role: 'PM', count: 0 }, { role: 'PL', count: 0 },
    { role: '분석가', count: 0 }, { role: '설계자', count: 0 },
    { role: '프로그래머', count: 2 }, { role: '테스터', count: 1 },
  ])
  assert.equal(headcount(rows), 2)
  assert.ok(roleCounts([]).every(({ count }) => count === 0))
})

test('idle developers exclude anyone assigned today', () => {
  const developers = [{ employeeId: 'A' }, { employeeId: 'B' }, { employeeId: 'Z' }]
  assert.deepEqual(idleDevelopers(developers, [row(1, 'A', '가', 'P1', 'PM')]).map((item) => item.employeeId), ['B', 'Z'])
  const hired = [{ employeeId: 'A', hireDate: '2026-11-12' }, { employeeId: 'B', hireDate: '2027-03-01' }]
  assert.deepEqual(activeDevelopers(hired, '2026-11-12').map((item) => item.employeeId), ['A'])
})

test('ending soon includes today and the limit day, sorted by end date', () => {
  const rows = [row(1, 'A', '가', 'P1', 'PM', '2026-01-01', '2026-12-12'), row(2, 'B', '나', 'P1', 'PL', '2026-01-01', '2026-11-12'), row(3, 'C', '다', 'P1', 'PL', '2026-01-01', '2026-12-13')]
  assert.deepEqual(endingSoon(rows, '2026-11-12').map((item) => item.assignmentId), [2, 1])
})

test('own history splits into current, upcoming and past', () => {
  const rows = [row(1, 'A', '가', 'P1', 'PM', '2026-01-01', '2026-11-12'), row(2, 'A', '가', 'P2', 'PL', '2026-12-01', '2027-01-01'), row(3, 'A', '가', 'P3', 'PL', '2025-01-01', '2025-02-01')]
  const split = splitHistory(rows, '2026-11-12')
  assert.deepEqual([split.current, split.upcoming, split.past].map((list) => list.map((item) => item.assignmentId)), [[1], [2], [3]])
})

test('assignment picker shows projects assigned today, waiting, or not yet hired', () => {
  const rows = [row(1, 'A', '가', 'P1', 'PM'), row(2, 'A', '가', 'P2', 'PL'), row(3, 'A', '가', 'P2', '설계자'), row(4, 'B', '나', 'P3', '테스터')]
  assert.equal(staffingLabel({ employeeId: 'A', hireDate: '2025-01-01' }, rows, 'P2', '2026-11-12'), '투입 중: P1, 이 프로젝트')
  assert.equal(staffingLabel({ employeeId: 'B', hireDate: '2025-01-01' }, rows, 'P9', '2026-11-12'), '투입 중: P3')
  assert.equal(staffingLabel({ employeeId: 'C', hireDate: '2025-01-01' }, rows, 'P9', '2026-11-12'), '대기')
  assert.equal(staffingLabel({ employeeId: 'C', hireDate: '2026-12-01' }, rows, 'P9', '2026-11-12'), '입사 예정')
})

test('workforce summary counts every job group but only developers as busy or idle', async () => {
  const { workforceSummary } = await import('../src/services/dashboard.js')
  const employees = [
    { employeeId: '1', jobGroup: '개발', employmentStatus: '재직', hireDate: '2020-01-01', techGrade: '중급', hasAccount: true },
    { employeeId: '2', jobGroup: '개발', employmentStatus: '재직', hireDate: '2021-01-01', techGrade: null, hasAccount: true },
    { employeeId: '3', jobGroup: '개발', employmentStatus: '재직', hireDate: '2026-12-14', techGrade: null, hasAccount: false },
    { employeeId: '4', jobGroup: '마케팅', employmentStatus: '재직', hireDate: '2022-01-01', hasAccount: true },
    { employeeId: '5', jobGroup: '마케팅', employmentStatus: '퇴직', hireDate: '2019-01-01', hasAccount: true },
  ]
  const [dev, marketing] = workforceSummary(employees, '2026-12-01', [{ employeeId: '1' }])
  assert.deepEqual(dev, { jobGroup: '개발', active: 2, upcoming: 1, noAccount: 1, ungraded: 1, busy: 1, idle: 1 })
  assert.deepEqual(marketing, { jobGroup: '마케팅', active: 1, upcoming: 0, noAccount: 0, ungraded: null, busy: null, idle: null })
  assert.equal(workforceSummary(employees, '2026-12-01')[0].busy, null, 'no staffing data for HR')
})

test('releasing developers: ending within 30 days, and who has nothing lined up after the window', () => {
  const today = '2026-12-01'
  const rows = [
    { assignmentId: 1, employeeId: 'a', employeeName: '가', assignEndDate: '2026-12-10' },
    { assignmentId: 2, employeeId: 'b', employeeName: '나', assignEndDate: '2026-12-20' },
    { assignmentId: 3, employeeId: 'b', employeeName: '나', assignEndDate: '2026-12-25' },
    { assignmentId: 4, employeeId: 'c', employeeName: '다', assignEndDate: '2027-03-31' },
  ]
  // b moves on to another project that runs past the window
  const upcoming = [...rows, { assignmentId: 5, employeeId: 'b', assignStartDate: '2026-12-28', assignEndDate: '2027-02-28' }]
  const result = releasingDevelopers(rows, upcoming, today)
  assert.deepEqual(result.people, ['a', 'b'], 'counted once per person')
  assert.deepEqual(result.unplanned, ['a'])
  assert.equal(result.ending.length, 3)
})
