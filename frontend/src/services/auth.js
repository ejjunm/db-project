import { api } from './api'
export const AUTH_LEVELS = { EMPLOYEE: '일반직원', MANAGER: '경영진' }
export const sessionUser = (me) => ({ ...me, name: me.employeeName, email: me.loginId })
export const getSession = async () => sessionUser(await api('/me'))
export async function login(email, password) {
  await api('/auth/login', { method: 'POST', body: { loginId: email.trim().toLowerCase(), password }, anonymous: true })
  return getSession()
}
export const register = (body) => api('/auth/signup', { method: 'POST', body, anonymous: true })
export const logout = () => api('/auth/logout', { method: 'POST' })
