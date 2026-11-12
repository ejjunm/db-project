import { addDays } from './dashboard.js'

// Evaluation opens the day after the project's actual end date (DAR-014).
export const evaluationOpenDate = (actualEndDate) => addDays(actualEndDate, 1)
export const canEvaluate = (actualEndDate, today) => Boolean(actualEndDate) && actualEndDate < today

// My projects from history, evaluable ones first, then the most recently ended.
export function evaluationProjects(history, today) {
  const projects = new Map()
  for (const row of history) projects.set(row.projectId, { projectId: row.projectId, projectName: row.projectName, actualEndDate: row.projectActualEndDate, open: canEvaluate(row.projectActualEndDate, today) })
  return [...projects.values()].sort((a, b) => Number(b.open) - Number(a.open) || (b.actualEndDate || '').localeCompare(a.actualEndDate || ''))
}

export function evaluationTypesFor(members, employeeId) {
  const member = members.find((item) => item.employeeId === employeeId)
  if (!member) return []
  return member.roles.includes('PM') ? ['PM', '고객'] : ['동료']
}

// Only the permitted input fields are sent. The server owns evaluator identity and date.
export function evaluationPayload(values) {
  return {
    evaluationType: values.evaluationType,
    evaluateeEmployeeId: values.evaluateeEmployeeId,
    ...(values.evaluationType === '고객' ? { evaluatorContactId: Number(values.evaluatorContactId) } : {}),
    workScore: Number(values.workScore),
    workComment: values.workComment?.trim() || null,
    commScore: Number(values.commScore),
    commComment: values.commComment?.trim() || null,
  }
}

export function evaluationError(body, members, employeeId) {
  if (!evaluationTypesFor(members, employeeId).includes(body.evaluationType)) return '참여 직무에 맞는 평가 유형을 선택해 주세요.'
  if (!members.some((member) => member.employeeId === body.evaluateeEmployeeId)) return '평가할 프로젝트 참여자를 선택해 주세요.'
  if (body.evaluationType !== '고객' && body.evaluateeEmployeeId === employeeId) return '자기 자신을 평가할 수 없습니다.'
  if (body.evaluationType === '고객' && (!Number.isSafeInteger(body.evaluatorContactId) || body.evaluatorContactId < 1)) return '고객사 담당자를 선택해 주세요.'
  if (![body.workScore, body.commScore].every((score) => Number.isInteger(score) && score >= 1 && score <= 5)) return '두 점수는 각각 1~5 사이의 정수여야 합니다.'
  if ((body.workComment?.length || 0) > 1000 || (body.commComment?.length || 0) > 1000) return '평가 의견은 각각 1000자 이내로 입력해 주세요.'
  return ''
}

// Evaluatees I already evaluated in this project and type, with counts.
// Customer entries are unique per contact, so the page only shows their count instead of blocking.
export function evaluatedTargets(written, projectId, type) {
  const counts = new Map()
  for (const item of written) {
    if (item.projectId === projectId && item.evaluationType === type) counts.set(item.evaluateeEmployeeId, (counts.get(item.evaluateeEmployeeId) || 0) + 1)
  }
  return counts
}

export function evaluationResultError(filters) {
  if (!filters.employeeId && !filters.projectId) return '직원 또는 프로젝트를 하나 이상 선택해 주세요.'
  if (filters.employeeId && !/^[0-9]{8}$/.test(filters.employeeId)) return '직원번호는 숫자 8자리입니다.'
  if (filters.projectId && !/^P[0-9]{7}$/.test(filters.projectId)) return '프로젝트 번호 형식을 확인해 주세요.'
  if (filters.type && !['고객', 'PM', '동료'].includes(filters.type)) return '평가 유형을 확인해 주세요.'
  return ''
}
