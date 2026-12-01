import { test } from 'node:test'
import assert from 'node:assert/strict'
import { evaluationCsv, historyDateError, incentiveCsv, incentivePresets, incentiveSummary, periodError, projectCounts, reportAssignments, toCsv } from '../src/services/reporting.js'

test('incentive range accepts all history and inclusive same-day range; rejects partial and reversed ranges', () => {
  assert.equal(periodError('', ''), '')
  assert.equal(periodError('2026-11-11', '2026-11-11'), '')
  assert.ok(periodError('2026-11-11', ''))
  assert.ok(periodError('', '2026-11-11'))
  assert.ok(periodError('2026-11-12', '2026-11-11'))
})
test('history lookup includes today and rejects future or missing dates', () => {
  assert.equal(historyDateError('2026-11-11', '2026-11-11'), '')
  assert.equal(historyDateError('2025-01-01', '2026-11-11'), '')
  assert.ok(historyDateError('2026-11-12', '2026-11-11'))
  assert.ok(historyDateError('', '2026-11-11'))
})

test('csv escapes quotes, commas and line breaks and keeps formula-like text as text', () => {
  const csv = toCsv([['a', (row) => row.a], ['b', (row) => row.b]], [{ a: 'x,"y"', b: '줄\n바꿈' }, { a: '=SUM(1)', b: null }, { a: 4, b: -1 }])
  assert.equal(csv, 'a,b\r\n"x,""y""","줄\n바꿈"\r\n\'=SUM(1),\r\n4,-1')
})

test('incentive csv has one row per assignment and puts project averages on the first row only', () => {
  const report = { employees: [{
    employeeId: '20240002', employeeName: '박소연', employmentStatus: '재직', totalCareerText: '5년', totalCareerMonths: 60,
    assignments: [
      { assignmentId: 1, projectId: 'P2026001', projectName: '물류', role: 'PL', assignStartDate: '2026-07-01', assignEndDate: '2026-12-31' },
      { assignmentId: 2, projectId: 'P2026001', projectName: '물류', role: '설계자', assignStartDate: '2026-09-01', assignEndDate: '2026-09-30' },
    ],
    evaluationAverages: [{ projectId: 'P2026001', evaluationType: 'PM', evaluationCount: 1, workScoreAverage: 4, commScoreAverage: 5 }],
  }] }
  const lines = incentiveCsv(report).split('\r\n')
  assert.equal(lines.length, 3)
  assert.match(lines[0], /^직원번호,직원명,.*고객평가 수,.*PM평가 업무 평균,PM평가 소통 평균,.*동료평가 소통 평균$/)
  assert.match(lines[1], /,PL,2026-07-01,2026-12-31,,,,1,4,5,,,$/)
  assert.match(lines[2], /,설계자,2026-09-01,2026-09-30,,,,,,,,,$/)
})

test('evaluation csv uses readable type names', () => {
  const lines = evaluationCsv([{ evaluationId: 3, projectId: 'P2026002', projectName: '금융', evaluationType: '동료', evaluateeEmployeeId: '20250001', evaluateeEmployeeName: '이지수', workScore: 4, workComment: null, commScore: 5, commComment: '좋음', evaluationDate: '2026-07-10' }]).split('\r\n')
  assert.equal(lines[1], '3,P2026002,금융,동료평가,20250001,이지수,4,,5,좋음,2026-07-10')
})

test('incentive presets follow the current year and include the whole history', () => {
  const presets = Object.fromEntries(incentivePresets('2026-11-24'))
  assert.deepEqual(presets['올해 하반기'], { from: '2026-07-01', to: '2026-12-31' })
  assert.deepEqual(presets['작년'], { from: '2025-01-01', to: '2025-12-31' })
  assert.deepEqual(presets['전체 기간'], { from: '', to: '' })
  for (const [, range] of incentivePresets('2026-11-24')) assert.equal(periodError(range.from, range.to), '')
})
test('incentive summary weights averages by evaluation count and counts each project once', () => {
  const row = incentiveSummary({
    assignments: [{ projectId: 'P1' }, { projectId: 'P1' }, { projectId: 'P2' }],
    evaluationAverages: [
      { projectId: 'P1', evaluationType: 'PM', evaluationCount: 1, workScoreAverage: 5, commScoreAverage: 3 },
      { projectId: 'P2', evaluationType: '동료', evaluationCount: 3, workScoreAverage: '3.00', commScoreAverage: '5.00' },
    ],
  })
  assert.equal(row.projectCount, 2)
  assert.equal(row.evaluationCount, 4)
  assert.equal(row.workAverage, 3.5)
  assert.equal(row.commAverage, 4.5)
  const none = incentiveSummary({ assignments: [], evaluationAverages: [] })
  assert.equal(none.workAverage, null)
  assert.equal(none.evaluationCount, 0)
})

test('participation counts each project once and assignment rows keep the employee id', () => {
  const report = { employees: [
    { employeeId: 'a', assignments: [{ projectId: 'P1' }, { projectId: 'P1' }, { projectId: 'P2' }] },
    { employeeId: 'b', assignments: [] },
  ] }
  assert.deepEqual(projectCounts(report), { a: 2, b: 0 })
  assert.deepEqual(reportAssignments(report).map((row) => row.employeeId), ['a', 'a', 'a'])
  assert.deepEqual(projectCounts(null), {})
})
