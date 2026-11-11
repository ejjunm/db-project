import { projectError } from './domain.js'

export function projectUpdateError(value, project) {
  const invalid = projectError(value)
  if (invalid) return invalid
  if (!Number.isSafeInteger(value.customerId) || value.customerId < 1) return '고객사를 선택해 주세요.'
  const datesChanged = value.startDate !== project.startDate || value.endDate !== project.endDate
  if (datesChanged && project.hasEvaluation) return '평가가 등록된 프로젝트는 기간을 변경할 수 없습니다.'
  if (project.suspendDate && (project.suspendDate < value.startDate || project.suspendDate > value.endDate)) return '중단일이 수정할 프로젝트 기간 안에 있어야 합니다.'
  return ''
}

export function suspensionError(date, project, today) {
  if (!date || date < project.startDate || date > project.endDate) return '중단일은 프로젝트 시작일과 종료일 사이여야 합니다.'
  if (date < today) return '중단일은 오늘보다 빠를 수 없습니다.'
  if (project.hasEvaluation) return '평가가 등록된 프로젝트는 중단일을 변경할 수 없습니다.'
  return ''
}

export function assignmentPeriodError(value, assignment, project, employee, baseDate, assignments) {
  if (!value.assignStartDate || !value.assignEndDate || value.assignStartDate > value.assignEndDate) return '투입 시작일과 종료일을 확인해 주세요.'
  if (assignment.assignStartDate <= baseDate && value.assignStartDate !== assignment.assignStartDate) return '이미 시작된 투입은 시작일을 바꿀 수 없습니다.'
  if (value.assignStartDate < project.startDate || value.assignEndDate > project.actualEndDate) return '투입 기간은 프로젝트 착수일과 실제 종료일 사이여야 합니다.'
  if (value.assignStartDate < employee.hireDate) return '투입 시작일은 입사일보다 빠를 수 없습니다.'
  if (assignments.some((item) => item.assignmentId !== assignment.assignmentId
    && item.employeeId === assignment.employeeId && item.role === assignment.role
    && item.assignStartDate <= value.assignEndDate && value.assignStartDate <= item.assignEndDate)) return '같은 직원·직무의 투입 기간이 겹칩니다.'
  return ''
}
