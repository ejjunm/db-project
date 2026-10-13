import { useState } from 'react'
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
import { calculateProjectStatus, initialAssignments, initialProjects } from './mocks/projectData'
import { getAccounts, getSession, logout } from './services/auth'
import { getFirstAllowedPath, getUserPermissions, hasPermission, loadPermissionAssignments, PERMISSIONS, updatePermissionAssignments } from './services/permissions'

function PermissionOnly({ permissions, permission, children }) {
  return hasPermission(permissions, permission)
    ? children
    : <Navigate to="/forbidden" replace />
}

export default function App() {
  const [user, setUser] = useState(getSession)
  const [projects, setProjects] = useState(initialProjects)
  const [assignments, setAssignments] = useState(initialAssignments)
  const [permissionAssignments, setPermissionAssignments] = useState(loadPermissionAssignments)
  const userPermissions = user ? getUserPermissions(user, permissionAssignments) : []

  function handleLogout() { logout(); setUser(null) }

  function handleCreateProject(project) {
    const year = project.startDate.slice(0, 4)
    const sequence = String(projects.length + 1).padStart(3, '0')
    const created = { ...project, id: `P${year}${sequence}`, status: calculateProjectStatus(project.startDate, project.endDate) }
    setProjects((current) => [created, ...current])
    setAssignments((current) => ({ ...current, [created.id]: [] }))
    return created
  }

  function handleAddAssignment(projectId, assignment) {
    const created = { ...assignment, id: `AS${Date.now()}` }
    setAssignments((current) => ({ ...current, [projectId]: [...(current[projectId] ?? []), created] }))
  }

  function handleSavePermissions(account, permissions) {
    setPermissionAssignments((current) => updatePermissionAssignments(current, account, permissions))
  }

  return (
    <BrowserRouter>
      <Routes>
        {['login', 'register', 'forgot-password'].map((mode) => (
          <Route key={mode} path={mode} element={user
            ? <Navigate to="/" replace />
            : <AuthPage key={mode} mode={mode} onLogin={setUser} />} />
        ))}
        <Route element={user
          ? <MainLayout user={user} permissions={userPermissions} onLogout={handleLogout} />
          : <Navigate to="/login" replace />}>
          <Route index element={<Navigate to={getFirstAllowedPath(userPermissions)} replace />} />
          <Route path="dashboard" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.DASHBOARD_VIEW}><DashboardPage user={user} permissions={userPermissions} /></PermissionOnly>} />
          <Route path="me" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.PROFILE_VIEW}><MyWorkspacePage user={user} mode="profile" /></PermissionOnly>} />
          <Route path="me/history" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.HISTORY_VIEW}><MyWorkspacePage user={user} mode="history" /></PermissionOnly>} />
          <Route path="evaluations/me" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.EVALUATION_VIEW}><MyWorkspacePage user={user} mode="evaluations" /></PermissionOnly>} />
          <Route path="forbidden" element={<AccessDeniedPage user={user} />} />
          <Route path="admin/permissions" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.PERMISSION_MANAGE}><PermissionManagementPage accounts={getAccounts()} permissionAssignments={permissionAssignments} onSave={handleSavePermissions} /></PermissionOnly>} />
          <Route path="projects" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.PROJECT_VIEW}><ProjectsPage projects={projects} permissions={userPermissions} /></PermissionOnly>} />
          <Route path="projects/new" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.PROJECT_CREATE}><ProjectCreatePage onCreate={handleCreateProject} /></PermissionOnly>} />
          <Route path="projects/:projectId" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.PROJECT_VIEW}><ProjectDetailPage projects={projects} assignments={assignments} permissions={userPermissions} /></PermissionOnly>} />
          <Route path="projects/:projectId/assignments" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.ASSIGNMENT_MANAGE}><ProjectAssignmentsPage projects={projects} assignments={assignments} onAddAssignment={handleAddAssignment} permissions={userPermissions} /></PermissionOnly>} />
          <Route path="assignments" element={<PermissionOnly permissions={userPermissions} permission={PERMISSIONS.ASSIGNMENT_MANAGE}><Navigate to="/projects" replace /></PermissionOnly>} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
    </BrowserRouter>
  )
}
