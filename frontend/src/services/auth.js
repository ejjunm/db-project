// Demo UI only. Replace with backend calls before real use.
// Registered accounts and passwords stay in memory and reset on a full reload.
export const AUTH_LEVELS = {
  EMPLOYEE: '일반직원',
  MANAGER: '경영진',
}

export const DEMO_ACCOUNTS = [
  { name: '김관리', email: 'manager@dbproject.local', password: 'Manager123!', authLevel: AUTH_LEVELS.MANAGER },
  { name: '이직원', email: 'employee@dbproject.local', password: 'Employee123!', authLevel: AUTH_LEVELS.EMPLOYEE },
]

const accounts = new Map(DEMO_ACCOUNTS.map((account) => [account.email, account]))
const SESSION_KEY = 'db-project-demo-session'
const normalizeEmail = (email) => email.trim().toLowerCase()
const isAuthLevel = (value) => Object.values(AUTH_LEVELS).includes(value)

export function getSession() {
  try {
    const user = JSON.parse(sessionStorage.getItem(SESSION_KEY))
    return user && typeof user.name === 'string' && typeof user.email === 'string' && isAuthLevel(user.authLevel)
      ? { name: user.name, email: user.email, authLevel: user.authLevel } : null
  } catch { return null }
}

export function login(email, password) {
  const account = accounts.get(normalizeEmail(email))
  if (!account || account.password !== password) {
    throw new Error('이메일 또는 비밀번호가 올바르지 않습니다. 다시 확인해 주세요.')
  }
  const user = { name: account.name, email: account.email, authLevel: account.authLevel }
  try { sessionStorage.setItem(SESSION_KEY, JSON.stringify(user)) } catch { /* Storage may be disabled. */ }
  return user
}

export function register({ name, email, password, confirmation }) {
  const normalizedEmail = normalizeEmail(email)
  if (!name.trim()) throw new Error('이름을 입력해 주세요.')
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalizedEmail)) throw new Error('올바른 이메일 주소를 입력해 주세요.')
  if (password.length < 8) throw new Error('비밀번호는 8자 이상이어야 합니다.')
  if (password !== confirmation) throw new Error('비밀번호가 일치하지 않습니다.')
  if (accounts.has(normalizedEmail)) throw new Error('테스트 세션에 이미 등록된 이메일입니다.')
  accounts.set(normalizedEmail, {
    name: name.trim(),
    email: normalizedEmail,
    password,
    authLevel: AUTH_LEVELS.EMPLOYEE,
  })
  return normalizedEmail
}

export function logout() {
  try { sessionStorage.removeItem(SESSION_KEY) } catch { /* Storage may be disabled. */ }
}

export function getAccounts() {
  return [...accounts.values()].map(({ name, email, authLevel }) => ({ name, email, authLevel }))
}
