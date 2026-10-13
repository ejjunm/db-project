import { useState } from 'react'
import { Link, useParams } from 'react-router'
import { employeeInfo, employees } from '../mocks/projectData'
import { hasPermission, PERMISSIONS } from '../services/permissions'

export default function ProjectAssignmentsPage({ projects, assignments, onAddAssignment, permissions }) {
  const { projectId } = useParams()
  const project = projects.find((item) => item.id === projectId)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const canDeleteAssignments = hasPermission(permissions, PERMISSIONS.ASSIGNMENT_DELETE)

  if (!project) {
    return <section className="panel not-found"><p className="eyebrow">ASSIGNMENT</p><h1>프로젝트를 찾을 수 없습니다.</h1><Link className="button primary compact" to="/projects">프로젝트 목록으로</Link></section>
  }

  const projectAssignments = assignments[project.id] ?? []

  function handleSubmit(event) {
    event.preventDefault()
    setError('')
    setNotice('')
    const form = event.currentTarget
    const data = new FormData(form)
    const assignment = {
      employeeId: data.get('employeeId'),
      role: data.get('role'),
      startDate: data.get('startDate'),
      endDate: data.get('endDate'),
    }
    if (assignment.startDate > assignment.endDate) {
      setError('투입 종료일은 시작일보다 빠를 수 없습니다.')
      return
    }
    if (assignment.startDate < project.startDate || assignment.endDate > project.endDate) {
      setError(`투입 기간은 프로젝트 기간(${project.startDate} ~ ${project.endDate}) 안에 있어야 합니다.`)
      return
    }
    const duplicate = projectAssignments.some((item) => item.employeeId === assignment.employeeId && item.role === assignment.role)
    if (duplicate) {
      setError('같은 직원과 직무의 투입 정보가 이미 등록되어 있습니다.')
      return
    }
    onAddAssignment(project.id, assignment)
    form.reset()
    setNotice('인력이 프로젝트에 배정되었습니다.')
  }

  return (
    <section className="content-page">
      <div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link><span>/</span><Link to={`/projects/${project.id}`}>{project.name}</Link><span>/</span><span>인력 배정</span></div>
      <div className="page-header"><div><p className="eyebrow">ASSIGNMENT</p><h1>인력 배정</h1><p>{project.name} · <span className="mono">{project.id}</span></p></div><Link className="button ghost compact" to={`/projects/${project.id}`}>프로젝트 상세</Link></div>

      <div className="assignment-layout">
        <form className="panel form-panel assignment-form" onSubmit={handleSubmit}>
          <div className="form-section-heading"><span>01</span><div><h2>새 투입 등록</h2><p>직원, 직무와 투입 기간을 선택해 주세요.</p></div></div>
          {error && <div className="form-message error" role="alert">{error}</div>}
          {notice && <div className="form-message success" role="status">{notice}</div>}
          <label className="field">직원<select name="employeeId" required defaultValue=""><option value="" disabled>직원을 선택해 주세요</option>{employees.map((employee) => <option key={employee.id} value={employee.id}>{employee.name} · {employee.techGrade} · {employee.id}</option>)}</select></label>
          <label className="field">직무<select name="role" required defaultValue=""><option value="" disabled>직무를 선택해 주세요</option><option>PM</option><option>PL</option><option>개발자</option><option>QA</option></select></label>
          <div className="form-grid"><label className="field">투입 시작일<input name="startDate" type="date" min={project.startDate} max={project.endDate} required /></label><label className="field">투입 종료일<input name="endDate" type="date" min={project.startDate} max={project.endDate} required /></label></div>
          <div className="form-note"><strong>프로젝트 기간</strong><span>{project.startDate} ~ {project.endDate}</span></div>
          <button className="button primary full" type="submit">인력 배정 등록</button>
        </form>

        <section className="panel table-panel assignment-list">
          <div className="panel-heading"><div><h2>현재 투입 현황</h2><p>총 {projectAssignments.length}명</p></div></div>
          <div className="assignment-cards">
            {projectAssignments.map((assignment) => {
              const employee = employeeInfo(assignment.employeeId)
              return <article key={assignment.id} className="assignment-card"><div className="employee-avatar">{employee?.name.charAt(0)}</div><div className="assignment-card-content"><h3>{employee?.name}<span>{assignment.role}</span></h3><p>{assignment.employeeId} · {employee?.techGrade}</p><small>{assignment.startDate} ~ {assignment.endDate}</small></div>{canDeleteAssignments && <button className="delete-button assignment-delete" type="button" data-action="delete-assignment" data-assignment-id={assignment.id} title="백엔드 API 연결 예정" aria-label={`${employee?.name} 투입 정보 삭제`}>삭제</button>}</article>
            })}
            {projectAssignments.length === 0 && <div className="empty-state"><strong>등록된 투입 정보가 없습니다.</strong><p>왼쪽 입력란에서 첫 번째 인력을 배정해 주세요.</p></div>}
          </div>
        </section>
      </div>
    </section>
  )
}
