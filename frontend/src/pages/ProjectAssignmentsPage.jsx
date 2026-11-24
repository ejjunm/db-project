import { useState } from 'react'
import { Link, useParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import AssignmentsTable from '../components/AssignmentsTable'
import AssignmentPeriodEditor from '../components/AssignmentPeriodEditor'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { api, query } from '../services/api'
import { staffingLabel } from '../services/dashboard'
import { assignmentError, ROLES, todaySeoul } from '../services/domain'

export default function ProjectAssignmentsPage() {
  const { projectId } = useParams()
  const path = `/projects/${encodeURIComponent(projectId)}`
  const project = useResource(path)
  const assignments = useResource(`${path}/assignments?current=false`)
  const employees = useResource('/employees?jobGroup=개발&status=재직')
  const today = todaySeoul()
  // Today's assignments label each employee in the picker; without them the picker still works.
  const current = useResource(`/history/assignments${query({ date: today })}`)
  const skills = useResource('/skills')
  const [skillId, setSkillId] = useState('')
  // Filtered on the client so the form is not reloaded while the skill search runs.
  const skilled = useResource(skillId ? `/employees${query({ jobGroup: '개발', status: '재직', skillId })}` : null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [employeeId, setEmployeeId] = useState('')
  const [editing, setEditing] = useState(null)
  const employee = employees.data?.find((item) => item.employeeId === employeeId)
  const skilledIds = skilled.data && new Set(skilled.data.map((item) => item.employeeId))
  const choices = skillId ? (skilledIds ? employees.data?.filter((item) => skilledIds.has(item.employeeId)) || [] : []) : employees.data || []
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
      form.reset(); setEmployeeId(''); setEditing(null); assignments.reload(); current.reload(); setNotice('인력이 배정되었습니다.')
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
      setEditing(null); assignments.reload(); current.reload(); setNotice('투입 기간을 수정했습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const p = project.data
  return <section className="content-page">
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={project}><RemoteState resource={assignments}>{p && assignments.data && <>
      <PageHeader breadcrumb={<><Link to="/projects">프로젝트 관리</Link><span>/</span><Link to={`/projects/${p.projectId}`}>{p.projectId}</Link><span>/</span><span>인력 배정</span></>} eyebrow={`STAFFING · ${p.projectId}`} title={p.projectName}
        description={`투입 가능 기간 ${p.startDate} ~ ${p.actualEndDate} · ${assignments.data.baseDate} 기준 투입 ${assignments.data.currentHeadcount}명`}
        actions={<Link className="button ghost" to={`/projects/${p.projectId}`}>프로젝트 상세</Link>} />
      {editing && <AssignmentPeriodEditor key={editing.assignmentId} assignment={editing} project={p} data={assignments.data} busy={busy} onSave={savePeriod} onClose={() => setEditing(null)} />}
      <div className="assignment-layout"><RemoteState resource={employees}>
      <form className="panel form-panel" onSubmit={submit}><h2>인력 배정 등록</h2><p className="help-text">재직 중인 개발 직군 직원만 배정할 수 있습니다. 한 프로젝트의 PM은 한 명이며, 같은 직원·직무의 기간은 겹칠 수 없습니다. 직원 목록에는 {today} 기준 투입 상태가 함께 표시됩니다.</p>
        <fieldset disabled={busy || !employees.data?.length}>
          <label className="field">보유 기술로 찾기<select value={skillId} onChange={(event) => { setSkillId(event.target.value); setEmployeeId('') }}><option value="">전체 기술</option>{skills.data?.map((skill) => <option key={skill.skillId} value={skill.skillId}>{skill.skillName} · {skill.category}</option>)}</select></label>
          {skillId && skilled.data && !choices.length && <p className="help-text">이 기술을 가진 재직 개발자가 없습니다.</p>}
          <label className="field">직원 ({choices.length}명)<SearchSelect key={skillId} name="employeeId" items={choices} value={employeeId} onChange={setEmployeeId}
            placeholder={skillId && !skilled.data ? '기술 보유자 조회 중…' : '이름 또는 직원번호로 검색'}
            getKey={(item) => item.employeeId} getLabel={(item) => item.employeeName}
            getDetail={(item) => `${item.techGrade || '등급 미정'}${current.data ? ` · ${staffingLabel(item, current.data, projectId, today)}` : ''}`} /></label>
          <label className="field">직무<select name="role" defaultValue="" required><option value="" disabled>직무 선택</option>{ROLES.map((role) => <option key={role}>{role}</option>)}</select></label>
          <div className="form-grid"><label className="field">투입 시작일<input name="assignStartDate" type="date" required min={employee?.hireDate > p.startDate ? employee.hireDate : p.startDate} max={p.actualEndDate} /></label>
          <label className="field">투입 종료일<input name="assignEndDate" type="date" required min={p.startDate} max={p.actualEndDate} /></label></div>
          <div className="form-actions"><button className="button primary">{busy ? '처리 중…' : '배정 등록'}</button></div>
        </fieldset>{employees.data?.length === 0 && <p className="help-text">배정 가능한 재직 개발자가 없습니다.</p>}
      </form></RemoteState><AssignmentsTable data={assignments.data} onCancel={cancel} onEdit={(item) => { setError(''); setNotice(''); setEditing(item) }} busy={busy} />
    </div></>}</RemoteState></RemoteState>
  </section>
}
