export const EDUCATIONS = ['고졸 이하', '전문학사', '학사', '석사', '박사']
export const JOB_GROUPS = ['개발', '마케팅', '경영관리', '연구개발']
export const ROLES = ['PM', 'PL', '분석가', '설계자', '프로그래머', '테스터']
export const STATUSES = { PLANNED: '예정', IN_PROGRESS: '수행 중', COMPLETED: '종료', SUSPENDED: '중단' }
export const EVALUATION_TYPES = { 고객: '고객평가', PM: 'PM평가', 동료: '동료평가' }
export function todaySeoul() {
  const parts = new Intl.DateTimeFormat('en-US', { timeZone: 'Asia/Seoul', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(new Date())
  const date = Object.fromEntries(parts.map(({ type, value }) => [type, value]))
  return `${date.year}-${date.month}-${date.day}`
}
export function passwordError(value) {
  return value.length < 8 || value.length > 64 || /\s/.test(value) || !/[A-Za-z]/.test(value) || !/[0-9]/.test(value) || !/[^A-Za-z0-9\s]/.test(value)
    ? '비밀번호는 영문, 숫자, 특수문자를 포함한 8~64자이며 공백은 사용할 수 없습니다.' : ''
}
export function projectError(project) {
  if (!project.projectName.trim()) return '프로젝트명을 입력해 주세요.'
  if (project.startDate > project.endDate) return '종료일은 시작일보다 빠를 수 없습니다.'
  return ''
}
export function assignmentError(value, project, employee, assignments) {
  if (!employee || employee.jobGroup !== '개발' || employee.employmentStatus !== '재직') return '재직 중인 개발 직군 직원만 배정할 수 있습니다.'
  if (!ROLES.includes(value.role)) return '직무를 선택해 주세요.'
  if (value.assignStartDate > value.assignEndDate) return '투입 종료일은 시작일보다 빠를 수 없습니다.'
  if (value.assignStartDate < project.startDate || value.assignEndDate > project.actualEndDate) return '투입 기간은 프로젝트 착수일과 실제 종료일 사이여야 합니다.'
  if (value.assignStartDate < employee.hireDate) return '투입 시작일은 입사일보다 빠를 수 없습니다.'
  if (assignments.some((item) => item.employeeId === value.employeeId && item.role === value.role && item.assignStartDate <= value.assignEndDate && value.assignStartDate <= item.assignEndDate)) return '같은 직원·직무의 투입 기간이 겹칩니다.'
  if (value.role === 'PM' && assignments.some((item) => item.role === 'PM' && item.employeeId !== value.employeeId)) return '이 프로젝트에는 이미 다른 PM이 있습니다.'
  return ''
}
