export const TECH_GRADES = ['초급', '중급', '고급', '특급']
export const SKILL_CATEGORIES = ['언어', '프레임워크', 'DBMS', '도구', '기타']

export function careerError(body, hireDate, careers, careerId = null) {
  if (!body.companyName.trim()) return '회사명을 입력해 주세요.'
  if (!body.startDate || !body.endDate) return '경력 시작일과 종료일을 입력해 주세요.'
  if (body.startDate > body.endDate) return '경력 종료일은 시작일보다 빠를 수 없습니다.'
  if (hireDate && body.endDate >= hireDate) return '경력 종료일은 현재 회사 입사일보다 앞이어야 합니다.'
  if (careers.some((item) => item.careerId !== careerId && item.startDate <= body.endDate && body.startDate <= item.endDate)) {
    return '다른 경력과 기간이 겹칩니다. 시작일과 종료일도 겹치지 않도록 입력해 주세요.'
  }
  return ''
}

// Masked RRN is never a form default; only an explicitly entered replacement is sent.
export function hrChanges(form, employee) {
  const body = {}
  for (const key of ['techGrade', 'hireDate', 'jobGroup']) {
    if (form[key] && form[key] !== employee[key]) body[key] = form[key]
  }
  if (form.rrn?.trim()) body.rrn = form.rrn.trim()
  return body
}
