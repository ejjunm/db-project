import { Link, useLocation, useParams } from 'react-router'
import { customerName, employeeInfo } from '../mocks/projectData'
import { hasPermission, PERMISSIONS } from '../services/permissions'

export default function ProjectDetailPage({ projects, assignments, permissions }) {
  const { projectId } = useParams()
  const location = useLocation()
  const project = projects.find((item) => item.id === projectId)
  const canManageAssignments = hasPermission(permissions, PERMISSIONS.ASSIGNMENT_MANAGE)
  const canDeleteAssignments = hasPermission(permissions, PERMISSIONS.ASSIGNMENT_DELETE)
  const canDeleteProject = hasPermission(permissions, PERMISSIONS.PROJECT_DELETE)

  if (!project) {
    return <section className="panel not-found"><p className="eyebrow">PROJECT</p><h1>프로젝트를 찾을 수 없습니다.</h1><Link className="button primary compact" to="/projects">프로젝트 목록으로</Link></section>
  }

  const members = assignments[project.id] ?? []
  return (
    <section className="content-page">
      <div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link><span>/</span><span>{project.id}</span></div>
      {location.state?.created && <div className="form-message success" role="status">프로젝트가 등록되었습니다.</div>}
      <div className="page-header">
        <div><p className="eyebrow">PROJECT DETAIL</p><h1>{project.name}</h1><p className="mono">{project.id}</p></div>
        <div className="header-actions"><span className={`status-chip status-${project.status.replace(' ', '-')}`}>{project.status}</span>{canDeleteProject && <button className="button danger compact" type="button" data-action="delete-project" data-project-id={project.id} title="백엔드 API 연결 예정">프로젝트 삭제</button>}{canManageAssignments && <Link className="button primary compact" to={`/projects/${project.id}/assignments`}>인력 배정 관리</Link>}</div>
      </div>

      <div className="detail-grid">
        <section className="panel detail-card">
          <div className="panel-heading"><div><p className="eyebrow">INFORMATION</p><h2>프로젝트 정보</h2></div></div>
          <dl className="detail-list">
            <div><dt>프로젝트 번호</dt><dd className="mono">{project.id}</dd></div>
            <div><dt>고객사</dt><dd>{customerName(project.customerId)}</dd></div>
            <div><dt>시작일</dt><dd>{project.startDate}</dd></div>
            <div><dt>종료일</dt><dd>{project.endDate}</dd></div>
          </dl>
        </section>
        <aside className="panel project-stat-card"><p className="eyebrow">ASSIGNMENTS</p><strong>{members.length}</strong><span>현재 등록된 투입 인원</span>{canManageAssignments && <Link to={`/projects/${project.id}/assignments`}>투입 현황 확인 →</Link>}</aside>
      </div>

      <section className="panel table-panel">
        <div className="panel-heading"><div><h2>프로젝트 투입 현황</h2><p>프로젝트에 배정된 인력과 기간입니다.</p></div>{canManageAssignments && <Link className="button ghost compact" to={`/projects/${project.id}/assignments`}>인력 추가</Link>}</div>
        <div className="table-scroll">
          <table>
            <thead><tr><th>직원번호</th><th>이름</th><th>기술등급</th><th>직무</th><th>투입 기간</th>{canDeleteAssignments && <th>관리</th>}</tr></thead>
            <tbody>
              {members.map((assignment) => {
                const employee = employeeInfo(assignment.employeeId)
                return <tr key={assignment.id}><td className="mono">{assignment.employeeId}</td><td><strong>{employee?.name}</strong></td><td>{employee?.techGrade}</td><td>{assignment.role}</td><td>{assignment.startDate} ~ {assignment.endDate}</td>{canDeleteAssignments && <td><button className="delete-button" type="button" data-action="delete-assignment" data-assignment-id={assignment.id} title="백엔드 API 연결 예정" aria-label={`${employee?.name} 투입 정보 삭제`}>삭제</button></td>}</tr>
              })}
              {members.length === 0 && <tr><td className="empty-cell" colSpan={canDeleteAssignments ? 6 : 5}>아직 배정된 인력이 없습니다.</td></tr>}
            </tbody>
          </table>
        </div>
      </section>
    </section>
  )
}
