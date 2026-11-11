import { useState } from 'react'
import { Link, useParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import AssignmentsTable from '../components/AssignmentsTable'
import AssignmentPeriodEditor from '../components/AssignmentPeriodEditor'
import { api } from '../services/api'
import { assignmentError, ROLES } from '../services/domain'

export default function ProjectAssignmentsPage() {
  const { projectId } = useParams()
  const path = `/projects/${encodeURIComponent(projectId)}`
  const project = useResource(path)
  const assignments = useResource(`${path}/assignments?current=false`)
  const employees = useResource('/employees?jobGroup=개발&status=재직')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [employeeId, setEmployeeId] = useState('')
  const [editing, setEditing] = useState(null)
  const employee = employees.data?.find((item) => item.employeeId === employeeId)
  async function submit(event) {
    event.preventDefault()
    if (busy) return
    const form = event.currentTarget
    const body = Object.fromEntries(new FormData(form))
    setError(''); setNotice('')
    const invalid = assignmentError(body, project.data, employee, assignments.data.assignments)
    if (invalid) { setError(invalid); return }
    setBusy(true)
    try {
      await api(`${path}/assignments`, { method: 'POST', body })
      form.reset(); setEmployeeId(''); setEditing(null); assignments.reload(); setNotice('인력이 배정되었습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function cancel(assignment) {
    if (busy || !window.confirm(`${assignment.employeeName}님의 이 투입을 취소하시겠습니까?`)) return
    setBusy(true); setError(''); setNotice('')
    try { await api(`/assignments/${assignment.assignmentId}`, { method: 'DELETE' }); setEditing(null); assignments.reload(); setNotice('투입이 취소되었습니다.') }
    catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function savePeriod(body) {
    if (busy || !editing) return
    setBusy(true); setError(''); setNotice('')
    try {
      await api(`/assignments/${editing.assignmentId}`, { method: 'PATCH', body })
      setEditing(null); assignments.reload(); setNotice('투입 기간을 수정했습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const p = project.data
  return <section className="content-page"><div className="breadcrumb"><Link to={`/projects/${projectId}`}>프로젝트 상세</Link> / 인력 배정</div><h1>인력 배정</h1>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={project}><RemoteState resource={assignments}>{p && assignments.data && <>
      {editing && <AssignmentPeriodEditor key={editing.assignmentId} assignment={editing} project={p} data={assignments.data} busy={busy} onSave={savePeriod} onClose={() => setEditing(null)} />}
      <div className="assignment-layout"><RemoteState resource={employees}>
      <form className="panel form-panel" onSubmit={submit}><h2>{p.projectName}</h2><p>투입 가능 기간: {p.startDate} ~ {p.actualEndDate}</p>
        <fieldset disabled={busy || !employees.data?.length}>
          <label className="field">직원<select name="employeeId" value={employeeId} onChange={(event) => setEmployeeId(event.target.value)} required><option value="">직원을 선택해 주세요</option>{employees.data?.map((item) => <option key={item.employeeId} value={item.employeeId}>{item.employeeName} · {item.employeeId} · {item.techGrade || '등급 미정'}</option>)}</select></label>
          <label className="field">직무<select name="role" defaultValue="" required><option value="" disabled>직무 선택</option>{ROLES.map((role) => <option key={role}>{role}</option>)}</select></label>
          <label className="field">투입 시작일<input name="assignStartDate" type="date" required min={employee?.hireDate > p.startDate ? employee.hireDate : p.startDate} max={p.actualEndDate} /></label>
          <label className="field">투입 종료일<input name="assignEndDate" type="date" required min={p.startDate} max={p.actualEndDate} /></label>
          <button className="button primary">{busy ? '처리 중…' : '인력 배정 등록'}</button>
        </fieldset>{employees.data?.length === 0 && <p>배정 가능한 재직 개발자가 없습니다.</p>}
      </form></RemoteState><AssignmentsTable data={assignments.data} onCancel={cancel} onEdit={(item) => { setError(''); setNotice(''); setEditing(item) }} busy={busy} />
    </div></>}</RemoteState></RemoteState>
  </section>
}
