import { useCallback, useEffect, useState } from 'react'
import { BrowserRouter, Navigate, Route, Routes } from 'react-router'
import MainLayout from './layouts/MainLayout'
import AccessDeniedPage from './pages/AccessDeniedPage'
import AuthPage from './pages/AuthPage'
import DashboardPage from './pages/DashboardPage'
import MyWorkspacePage from './pages/MyWorkspacePage'
import PermissionManagementPage from './pages/PermissionManagementPage'
import ProjectAssignmentsPage from './pages/ProjectAssignmentsPage'
import ProjectCreatePage from './pages/ProjectCreatePage'
import ProjectDetailPage from './pages/ProjectDetailPage'
import ProjectsPage from './pages/ProjectsPage'
import CustomersPage from './pages/CustomersPage'
import EvaluationCreatePage from './pages/EvaluationCreatePage'
import EvaluationResultsPage from './pages/EvaluationResultsPage'
import HistoryManagementPage from './pages/HistoryManagementPage'
import IncentivePage from './pages/IncentivePage'
import { getSession, logout } from './services/auth'
import { getUserPermissions } from './services/permissions'

export default function App() {
  const [user, setUser] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const restore = useCallback(async () => {
    setLoading(true)
    setError('')
    try { setUser(await getSession()) } catch (failure) {
      if (failure.status === 401) setUser(null)
      else setError(failure.message)
    } finally { setLoading(false) }
  }, [])
  useEffect(() => {
    const expired = () => { setUser(null); setError('') }
    // Picks up a role change made by another manager so the menus and routes match the server.
    const denied = () => getSession().then(
      (current) => setUser((previous) => previous && previous.authLevel === current.authLevel && previous.name === current.name ? previous : current),
      () => {},
    )
    window.addEventListener('session-expired', expired)
    window.addEventListener('access-denied', denied)
    let active = true
    getSession().then(
      (current) => { if (active) { setUser(current); setLoading(false) } },
      (failure) => { if (active) { if (failure.status !== 401) setError(failure.message); setLoading(false) } },
    )
    return () => { active = false; window.removeEventListener('session-expired', expired); window.removeEventListener('access-denied', denied) }
  }, [])
  async function handleLogout() {
    try { await logout(); setUser(null) } catch (failure) {
      if (failure.status === 401) setUser(null)
      else setError(failure.message)
    }
  }
  if (loading) return <div className="loading-state" role="status">로그인 상태 확인 중…</div>
  if (error) return <div className="panel startup-error" role="alert"><p>{error}</p><button className="button primary" onClick={restore}>다시 연결</button></div>
  const permissions = user ? getUserPermissions(user) : []
  const manager = (page) => user?.authLevel === '경영진' ? page : <Navigate to="/forbidden" replace />
  return <BrowserRouter><Routes>
    {['login', 'register', 'forgot-password'].map((mode) => <Route key={mode} path={mode} element={user ? <Navigate to="/" replace /> : <AuthPage key={mode} mode={mode} onLogin={setUser} />} />)}
    <Route element={user ? <MainLayout user={user} permissions={permissions} onLogout={handleLogout} /> : <Navigate to="/login" replace />}>
      <Route index element={<Navigate to="/dashboard" replace />} />
      <Route path="dashboard" element={<DashboardPage user={user} />} />
      <Route path="me" element={<MyWorkspacePage user={user} onUserChange={setUser} mode="profile" />} />
      <Route path="me/history" element={<MyWorkspacePage key="history" mode="history" />} />
      <Route path="evaluations/me" element={<MyWorkspacePage key="evaluations" mode="evaluations" />} />
      <Route path="evaluations/new" element={<EvaluationCreatePage user={user} />} />
      <Route path="evaluations/results" element={manager(<EvaluationResultsPage user={user} />)} />
      <Route path="forbidden" element={<AccessDeniedPage user={user} />} />
      <Route path="admin/permissions" element={manager(<PermissionManagementPage user={user} />)} />
      <Route path="admin/history" element={manager(<HistoryManagementPage />)} />
      <Route path="admin/incentive" element={manager(<IncentivePage user={user} />)} />
      <Route path="customers" element={manager(<CustomersPage />)} />
      <Route path="projects" element={manager(<ProjectsPage />)} />
      <Route path="projects/new" element={manager(<ProjectCreatePage />)} />
      <Route path="projects/:projectId" element={manager(<ProjectDetailPage />)} />
      <Route path="projects/:projectId/assignments" element={manager(<ProjectAssignmentsPage />)} />
      <Route path="assignments" element={manager(<Navigate to="/projects" replace />)} />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Route>
  </Routes></BrowserRouter>
}
