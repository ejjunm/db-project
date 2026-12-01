export const TECH_GRADES = ['초급', '중급', '고급', '특급']
// The first four are development skills; the next four belong to marketing, research and management staff.
export const SKILL_CATEGORIES = ['언어', '프레임워크', 'DBMS', '도구', '디자인·편집', '마케팅', '연구·분석', '경영지원', '기타']
export const DEVELOPMENT_CATEGORIES = ['언어', '프레임워크', 'DBMS', '도구']

// Mirrors the server's SkillDtos.cleanName: collapse spaces, 30 characters, letters/digits first, a few symbols.
export function skillNameError(value) {
  const name = value.trim().replace(/\s+/g, ' ')
  if (!name) return '기술명을 입력해 주세요.'
  return /^[가-힣A-Za-z0-9][가-힣A-Za-z0-9 .+#/·()&-]{0,29}$/.test(name) ? '' : '기술명은 30자 이내의 한글·영문·숫자로 입력해 주세요 (. + # / · - ( ) & 사용 가능).'
}

// Same comparison as the database's UQ_Skill_NormName index (case and spaces ignored).
export const sameSkillName = (a, b) => a.replace(/ /g, '').toUpperCase() === b.replace(/ /g, '').toUpperCase()

// What the signed-in HR/executive may do to one employee. Mirrors EmployeeAdminService:
// - only executives grant or revoke roles
// - HR cannot reset the password, change the employment status or cancel the registration of a privileged
//   account (HR or executive), so nobody can take over a colleague's or an executive's account
// - nobody edits their own HR record, role or employment status
export function managementLimits(actor, target) {
  const self = actor.employeeId === target.employeeId
  const executive = actor.authLevel === '경영진'
  const lockedAccount = target.authLevel !== '일반직원' && !executive
  const hasAccount = Boolean(target.loginId)
  const options = ['일반직원', ...(target.jobGroup === '경영관리' ? ['인사관리'] : []), '경영진']
  return {
    self,
    lockedAccount,
    hasAccount,
    resetPassword: !lockedAccount && hasAccount,
    reissueInvite: !lockedAccount && !hasAccount && target.employmentStatus === '재직',
    changeStatus: !self && !lockedAccount,
    changeAuth: executive && !self,
    editHr: !self,
    // The HR role belongs to HR staff (management job group, CK_Employee_HrRole); executives see why it is unavailable.
    hrRoleBlocked: executive && target.jobGroup !== '경영관리',
    authOptions: executive && !options.includes(target.authLevel) ? [...options, target.authLevel] : executive ? options : [target.authLevel],
  }
}

// Invite codes are typed as read out by HR: case, spaces and the hyphen do not matter.
export const inviteCodeValue = (value) => (value || '').replace(/[\s-]/g, '').toUpperCase()

// Client-side check before HR registers a new hire; the server re-validates everything.
export function registerError(form, today) {
  if (!form.employeeName.trim()) return '이름을 입력해 주세요.'
  if (!/^\d{6}-?\d{7}$/.test(form.rrn.trim())) return '주민등록번호는 숫자 13자리로 입력해 주세요.'
  if (!form.hireDate) return '입사일을 입력해 주세요.'
  const limit = new Date(`${today}T00:00:00Z`)
  limit.setUTCDate(limit.getUTCDate() + 365)
  if (form.hireDate > limit.toISOString().slice(0, 10)) return '입사 예정자는 입사일 1년 전부터 등록할 수 있습니다.'
  return ''
}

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
