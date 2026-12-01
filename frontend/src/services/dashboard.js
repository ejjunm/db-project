import { JOB_GROUPS, ROLES } from './domain.js'

const DAY = 86400000
const toTime = (date) => Date.parse(`${date}T00:00:00Z`)

export const daysBetween = (from, to) => Math.round((toTime(to) - toTime(from)) / DAY)

export function addDays(date, days) {
  return new Date(toTime(date) + days * DAY).toISOString().slice(0, 10)
}

// Elapsed share of a period, counting both end dates, clamped to 0–100.
export function periodProgress(start, end, today) {
  const total = daysBetween(start, end) + 1
  const elapsed = daysBetween(start, today) + 1
  return Math.min(100, Math.max(0, Math.round((elapsed / total) * 100)))
}

const roleOrder = (role) => (ROLES.includes(role) ? ROLES.indexOf(role) : ROLES.length)

// One employee may hold several roles in a project; they count once but keep every role row.
export function groupMembers(rows) {
  const members = new Map()
  for (const row of rows) {
    const member = members.get(row.employeeId) || { employeeId: row.employeeId, employeeName: row.employeeName, assignments: [] }
    member.assignments.push(row)
    members.set(row.employeeId, member)
  }
  return [...members.values()]
    .map((member) => ({ ...member, assignments: member.assignments.sort((a, b) => roleOrder(a.role) - roleOrder(b.role)) }))
    .sort((a, b) => roleOrder(a.assignments[0].role) - roleOrder(b.assignments[0].role) || a.employeeName.localeCompare(b.employeeName, 'ko'))
}

// Projects running today joined with today's assignments, busiest first.
export function projectStaffing(projects, rows) {
  const byProject = new Map()
  for (const row of rows) byProject.set(row.projectId, [...(byProject.get(row.projectId) || []), row])
  const running = projects.filter((project) => project.status === 'IN_PROGRESS' || byProject.has(project.projectId))
  return running
    .map((project) => ({ project, members: groupMembers(byProject.get(project.projectId) || []) }))
    .sort((a, b) => b.members.length - a.members.length || a.project.projectId.localeCompare(b.project.projectId))
}

export function roleCounts(rows) {
  // The same employee may hold this role in several projects or assignment periods.
  const employeesByRole = new Map(ROLES.map((role) => [role, new Set()]))
  for (const { role, employeeId } of rows) employeesByRole.get(role)?.add(employeeId)
  return ROLES.map((role) => ({ role, count: employeesByRole.get(role).size }))
}

export const headcount = (rows) => new Set(rows.map((row) => row.employeeId)).size

// Developers registered ahead of their hire date are not available yet.
export const activeDevelopers = (developers, today) => developers.filter((employee) => !employee.hireDate || employee.hireDate <= today)

export function idleDevelopers(developers, rows) {
  const busy = new Set(rows.map((row) => row.employeeId))
  return developers.filter((employee) => !busy.has(employee.employeeId))
}

// Staffing state shown next to an employee when assigning: today's projects, or waiting / not yet hired.
export function staffingLabel(employee, rows, projectId, today) {
  if (employee.hireDate && employee.hireDate > today) return '입사 예정'
  const projects = [...new Set(rows.filter((row) => row.employeeId === employee.employeeId).map((row) => row.projectId))]
  if (!projects.length) return '대기'
  return `투입 중: ${projects.map((id) => (id === projectId ? '이 프로젝트' : id)).join(', ')}`
}

export function endingSoon(rows, today, days = 30) {
  const limit = addDays(today, days)
  return rows
    .filter((row) => row.assignEndDate >= today && row.assignEndDate <= limit)
    .sort((a, b) => a.assignEndDate.localeCompare(b.assignEndDate) || a.employeeName.localeCompare(b.employeeName, 'ko'))
}

// Developers whose assignment ends within `days`, and which of them have nothing lined up after that window
// (no assignment running past it) — the people an executive needs to place next. `upcoming` is every
// assignment overlapping today..today+days (from the incentive report), so concurrent and follow-up work counts.
export function releasingDevelopers(rows, upcoming, today, days = 30) {
  const limit = addDays(today, days)
  const ending = endingSoon(rows, today, days)
  const continuing = new Set(upcoming.filter((row) => row.assignEndDate > limit).map((row) => row.employeeId))
  const people = [...new Set(ending.map((row) => row.employeeId))]
  return { ending, people, unplanned: people.filter((id) => !continuing.has(id)), continuing }
}

// Splits an employee's own history into current, upcoming and finished assignments.
export function splitHistory(rows, today) {
  const byStart = (a, b) => b.assignStartDate.localeCompare(a.assignStartDate)
  return {
    current: rows.filter((row) => row.assignStartDate <= today && today <= row.assignEndDate).sort(byStart),
    upcoming: rows.filter((row) => row.assignStartDate > today).sort((a, b) => a.assignStartDate.localeCompare(b.assignStartDate)),
    past: rows.filter((row) => row.assignEndDate < today).sort(byStart),
  }
}

// Whole-company staffing by job group. Only developers can be assigned (DAR-008), so the
// busy/idle columns exist for 개발 only; other groups show headcount instead of being counted as "idle".
// `rows` (today's assignments) may be omitted when the viewer cannot see staffing (HR).
export function workforceSummary(employees, today, rows = null) {
  const busy = new Set((rows || []).map((row) => row.employeeId))
  return JOB_GROUPS.map((jobGroup) => {
    const members = employees.filter((employee) => employee.jobGroup === jobGroup && employee.employmentStatus === '재직')
    const working = members.filter((employee) => !employee.hireDate || employee.hireDate <= today)
    const assignable = jobGroup === '개발' && rows
    return {
      jobGroup,
      active: working.length,
      upcoming: members.length - working.length,
      noAccount: members.filter((employee) => employee.hasAccount === false).length,
      ungraded: jobGroup === '개발' ? working.filter((employee) => !employee.techGrade).length : null,
      busy: assignable ? working.filter((employee) => busy.has(employee.employeeId)).length : null,
      idle: assignable ? working.filter((employee) => !busy.has(employee.employeeId)).length : null,
    }
  })
}
