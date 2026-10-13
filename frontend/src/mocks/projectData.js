export const customers = [
  { id: 'C001', name: '한빛테크' },
  { id: 'C002', name: '미래금융' },
  { id: 'C003', name: '세움물류' },
]

export const employees = [
  { id: 'E20260001', name: '김민준', jobGroup: '개발', techGrade: '중급' },
  { id: 'E20260002', name: '이서연', jobGroup: '개발', techGrade: '고급' },
  { id: 'E20260003', name: '박지훈', jobGroup: '개발', techGrade: '초급' },
  { id: 'E20260004', name: '최유진', jobGroup: '개발', techGrade: '중급' },
]

export const initialProjects = [
  {
    id: 'P2026001',
    name: '인사관리 시스템 고도화',
    customerId: 'C001',
    startDate: '2026-09-01',
    endDate: '2027-02-28',
    status: '수행 중',
  },
  {
    id: 'P2026002',
    name: '금융 데이터 통합 플랫폼',
    customerId: 'C002',
    startDate: '2026-11-02',
    endDate: '2027-05-31',
    status: '예정',
  },
  {
    id: 'P2025007',
    name: '물류 모니터링 대시보드',
    customerId: 'C003',
    startDate: '2026-03-02',
    endDate: '2026-09-30',
    status: '종료',
  },
]

export const initialAssignments = {
  P2026001: [
    { id: 'AS001', employeeId: 'E20260002', role: 'PM', startDate: '2026-09-01', endDate: '2027-02-28' },
    { id: 'AS002', employeeId: 'E20260001', role: '개발자', startDate: '2026-09-08', endDate: '2027-01-31' },
  ],
  P2026002: [
    { id: 'AS003', employeeId: 'E20260004', role: 'PM', startDate: '2026-11-02', endDate: '2027-05-31' },
  ],
  P2025007: [],
}

export function customerName(customerId) {
  return customers.find((customer) => customer.id === customerId)?.name ?? '-'
}

export function employeeInfo(employeeId) {
  return employees.find((employee) => employee.id === employeeId)
}

export function calculateProjectStatus(startDate, endDate) {
  const today = new Date()
  const start = new Date(`${startDate}T00:00:00`)
  const end = new Date(`${endDate}T23:59:59`)
  if (today < start) return '예정'
  if (today > end) return '종료'
  return '수행 중'
}
