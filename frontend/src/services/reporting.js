import { EVALUATION_TYPES } from './domain.js'

export function periodError(from, to) {
  if (Boolean(from) !== Boolean(to)) return '조회 시작일과 종료일을 함께 입력해 주세요.'
  if (from && from > to) return '조회 종료일은 시작일보다 빠를 수 없습니다.'
  return ''
}

// Period shortcuts for the incentive report, based on today's year.
export function incentivePresets(today) {
  const year = Number(today.slice(0, 4))
  const range = (y, from, to) => ({ from: `${y}-${from}`, to: `${y}-${to}` })
  return [
    ['올해', range(year, '01-01', '12-31')], ['올해 상반기', range(year, '01-01', '06-30')], ['올해 하반기', range(year, '07-01', '12-31')],
    ['작년', range(year - 1, '01-01', '12-31')], ['전체 기간', { from: '', to: '' }],
  ]
}

// One summary row per employee. Averages are weighted by evaluation count, so they equal
// the mean over every evaluation the employee received in those projects.
export function incentiveSummary(employee) {
  const count = employee.evaluationAverages.reduce((sum, average) => sum + average.evaluationCount, 0)
  const weighted = (key) => count ? employee.evaluationAverages.reduce((sum, average) => sum + Number(average[key]) * average.evaluationCount, 0) / count : null
  return {
    employee,
    projectCount: new Set(employee.assignments.map((assignment) => assignment.projectId)).size,
    evaluationCount: count,
    workAverage: weighted('workScoreAverage'),
    commAverage: weighted('commScoreAverage'),
  }
}

export function historyDateError(date, today) {
  if (!date) return '조회 날짜를 선택해 주세요.'
  if (date > today) return '오늘 또는 과거 날짜만 조회할 수 있습니다.'
  return ''
}

// Excel reads UTF-8 CSV correctly only with a BOM (added in downloadCsv).
// Text that starts like a formula is prefixed with ' so a spreadsheet keeps it as text.
export function toCsv(columns, rows) {
  const cell = (value) => {
    if (value === null || value === undefined) return ''
    let text = String(value)
    if (typeof value === 'string' && /^[=+\-@\t\r]/.test(text)) text = `'${text}`
    return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text
  }
  return [columns.map(([header]) => cell(header)), ...rows.map((row) => columns.map(([, pick]) => cell(pick(row))))]
    .map((line) => line.join(',')).join('\r\n')
}

// One row per assignment. A project's evaluation averages appear only on its first row for that employee,
// so an employee with several roles in one project is not counted twice when the sheet is summed (AS-27).
export function incentiveCsv(report) {
  const rows = report.employees.flatMap((employee) => {
    const seen = new Set()
    return employee.assignments.map((assignment) => {
      const first = !seen.has(assignment.projectId)
      seen.add(assignment.projectId)
      const averages = first ? employee.evaluationAverages.filter((average) => average.projectId === assignment.projectId) : []
      return { employee, assignment, averages: Object.fromEntries(averages.map((average) => [average.evaluationType, average])) }
    })
  })
  const average = (type, key) => (row) => row.averages[type]?.[key] ?? ''
  return toCsv([
    ['직원번호', (row) => row.employee.employeeId], ['직원명', (row) => row.employee.employeeName], ['재직 상태', (row) => row.employee.employmentStatus],
    ['총 경력', (row) => row.employee.totalCareerText ?? ''], ['총 경력(개월)', (row) => row.employee.totalCareerMonths ?? ''],
    ['프로젝트번호', (row) => row.assignment.projectId], ['프로젝트명', (row) => row.assignment.projectName], ['직무', (row) => row.assignment.role],
    ['투입 시작일', (row) => row.assignment.assignStartDate], ['투입 종료일', (row) => row.assignment.assignEndDate],
    ...Object.entries(EVALUATION_TYPES).flatMap(([type, label]) => [
      [`${label} 수`, average(type, 'evaluationCount')], [`${label} 업무 평균`, average(type, 'workScoreAverage')], [`${label} 소통 평균`, average(type, 'commScoreAverage')],
    ]),
  ], rows)
}

export function evaluationCsv(evaluations) {
  return toCsv([
    ['평가번호', (row) => row.evaluationId], ['프로젝트번호', (row) => row.projectId], ['프로젝트명', (row) => row.projectName],
    ['평가 유형', (row) => EVALUATION_TYPES[row.evaluationType]], ['피평가자 번호', (row) => row.evaluateeEmployeeId], ['피평가자', (row) => row.evaluateeEmployeeName],
    ['업무 점수', (row) => row.workScore], ['업무 의견', (row) => row.workComment], ['소통 점수', (row) => row.commScore], ['소통 의견', (row) => row.commComment],
    ['평가일', (row) => row.evaluationDate],
  ], evaluations)
}

export function downloadCsv(filename, csv) {
  const url = URL.createObjectURL(new Blob(['﻿', csv], { type: 'text/csv;charset=utf-8' }))
  const link = document.createElement('a')
  link.href = url
  link.download = filename
  link.click()
  URL.revokeObjectURL(url)
}

// Projects each employee has taken part in, from a whole-period incentive report ({ employees: [{ employeeId, assignments }] }).
// Used to order and label employee pickers by participation.
export function projectCounts(report) {
  return Object.fromEntries((report?.employees || []).map((employee) => [employee.employeeId, new Set(employee.assignments.map((row) => row.projectId)).size]))
}

// Flattens an incentive report into assignment rows that carry the employee id.
export const reportAssignments = (report) => (report?.employees || []).flatMap((employee) => employee.assignments.map((row) => ({ ...row, employeeId: employee.employeeId })))
