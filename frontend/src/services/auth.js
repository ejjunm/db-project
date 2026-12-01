import { api } from './api.js'
export const AUTH_LEVELS = { EMPLOYEE: '일반직원', HR: '인사관리', MANAGER: '경영진' }
// The stored code stays short; screens show the department-style name.
export const AUTH_LEVEL_LABELS = { 일반직원: '일반직원', 인사관리: '인사·경영관리', 경영진: '경영진' }
export const authLabel = (level) => AUTH_LEVEL_LABELS[level] || level
export const sessionUser = (me) => ({ ...me, name: me.employeeName, email: me.loginId })
export const getSession = async () => sessionUser(await api('/me'))
export async function login(email, password) {
  await api('/auth/login', { method: 'POST', body: { loginId: email.trim().toLowerCase(), password }, anonymous: true })
  return getSession()
}
// Sign-up is two steps: prove you are the person HR registered, then create the account.
export const verifySignup = (body) => api('/auth/signup/verify', { method: 'POST', body, anonymous: true })
export const register = (body) => api('/auth/signup', { method: 'POST', body, anonymous: true })
export const logout = () => api('/auth/logout', { method: 'POST' })
