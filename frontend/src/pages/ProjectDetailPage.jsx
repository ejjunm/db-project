import { useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import AssignmentsTable from '../components/AssignmentsTable'
import { api } from '../services/api'
import { STATUSES, todaySeoul } from '../services/domain'
import { projectUpdateError, suspensionError } from '../services/projectActions'

function ProjectEditForm({ project, busy, onSave, onClose }) {
  const customers = useResource('/customers')
  const [error, setError] = useState('')
  function submit(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const body = { ...values, projectName: values.projectName.trim(), customerId: Number(values.customerId) }
    const invalid = projectUpdateError(body, project)
    setError(invalid)
    if (!invalid) onSave(body)
  }
  return <section className="panel form-panel"><h2>프로젝트 수정</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <RemoteState resource={customers}><form onSubmit={submit}><fieldset disabled={busy || !customers.data?.length}>
      <label className="field">프로젝트명<input name="projectName" defaultValue={project.projectName} required maxLength={100} /></label>
      <label className="field">고객사<select name="customerId" defaultValue={project.customerId} required>{customers.data?.map((c) => <option key={c.customerId} value={c.customerId}>{c.customerName}</option>)}</select></label>
      <div className="form-grid"><label className="field">시작일<input name="startDate" type="date" defaultValue={project.startDate} readOnly={project.hasEvaluation} required /></label><label className="field">종료일<input name="endDate" type="date" defaultValue={project.endDate} readOnly={project.hasEvaluation} required /></label></div>
      {project.hasEvaluation && <p className="help-text">평가가 있어 기간을 변경할 수 없습니다. 기존 고객평가와 다른 고객사로의 변경도 제한됩니다.</p>}
      <p className="help-text">기간을 줄이기 전에 해당 기간을 벗어나는 투입을 먼저 조정해 주세요.</p>
      <div className="form-actions"><button type="button" className="button ghost" onClick={onClose}>닫기</button><button className="button primary">변경 저장</button></div>
    </fieldset></form></RemoteState>
  </section>
}

function SuspensionForm({ project, busy, onSave, onCancel, today }) {
  const [error, setError] = useState('')
  const suspended = Boolean(project.suspendDate)
  const editableDate = today <= project.endDate && !project.hasEvaluation
  const initialDate = project.suspendDate && project.suspendDate >= today ? project.suspendDate : today
  function submit(event) {
    event.preventDefault()
    const suspendDate = new FormData(event.currentTarget).get('suspendDate')
    const invalid = suspensionError(suspendDate, project, today)
    setError(invalid)
    if (!invalid && window.confirm('중단일 이후에 시작하는 투입은 삭제되고, 중단일을 넘는 투입은 종료일이 단축됩니다. 진행하시겠습니까?')) onSave(suspendDate)
  }
  return <section className="panel form-panel"><h2>{suspended ? '프로젝트 중단 관리' : '프로젝트 중단'}</h2>
    <p className="help-text">중단 처리로 삭제되거나 단축된 투입은 중단일 변경·중단 취소 시 자동 복원되지 않습니다.</p>
    {error && <p className="form-message error" role="alert">{error}</p>}
    {project.hasEvaluation ? <p>평가가 등록되어 중단일 변경과 중단 취소가 제한됩니다.</p> : <>
      {editableDate ? <form onSubmit={submit}><fieldset disabled={busy}>
        <label className="field">중단일<input name="suspendDate" type="date" defaultValue={initialDate} min={today > project.startDate ? today : project.startDate} max={project.endDate} required /></label>
        <button className="button danger">{suspended ? '중단일 변경' : '중단 처리'}</button>
      </fieldset></form> : <p>프로젝트 종료일이 지나 중단일을 새로 지정할 수 없습니다.</p>}
      {suspended && <div className="form-actions"><button className="button ghost" disabled={busy} onClick={() => { if (window.confirm('프로젝트 중단을 취소하시겠습니까? 이전에 삭제되거나 단축된 투입은 자동 복원되지 않습니다.')) onCancel() }}>중단 취소</button></div>}
    </>}
  </section>
}

export default function ProjectDetailPage() {
  const { projectId } = useParams()
  const project = useResource(`/projects/${encodeURIComponent(projectId)}`)
  const assignments = useResource(`/projects/${encodeURIComponent(projectId)}/assignments?current=false`)
  const navigate = useNavigate()
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  const [notice, setNotice] = useState('')
  const [editing, setEditing] = useState(false)
  const today = todaySeoul()
  async function change(suffix, method, body, message) {
    if (busy) return
    setBusy(true); setError(''); setNotice('')
    try {
      await api(`/projects/${encodeURIComponent(projectId)}${suffix}`, { method, ...(body ? { body } : {}) })
      setEditing(false); project.reload(); assignments.reload(); setNotice(message)
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function cancelProject() {
    if (busy || !window.confirm('프로젝트와 연결된 투입 정보를 취소하시겠습니까?')) return
    setBusy(true); setError(''); setNotice('')
    try { await api(`/projects/${encodeURIComponent(projectId)}`, { method: 'DELETE' }); navigate('/projects', { replace: true }) }
    catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const p = project.data
  return <section className="content-page"><div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link> / 상세</div>
    {error && <p className="form-message error" role="alert">{error}</p>}
    {notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={project}>{p && <>
      <div className="page-header"><div><p className="eyebrow">{p.projectId}</p><h1>{p.projectName}</h1></div><div className="header-actions"><span className={`status-chip ${p.status}`}>{STATUSES[p.status]}</span><button className="button ghost" disabled={busy} onClick={() => setEditing(!editing)}>프로젝트 수정</button><Link className="button primary" to={`/projects/${p.projectId}/assignments`}>인력 배정 관리</Link>{p.startDate > today && <button className="button danger" onClick={cancelProject} disabled={busy}>프로젝트 취소</button>}</div></div>
      <section className="panel detail-card"><dl className="detail-list"><div><dt>고객사</dt><dd>{p.customerName}</dd></div><div><dt>기간</dt><dd>{p.startDate} ~ {p.endDate}</dd></div><div><dt>중단일</dt><dd>{p.suspendDate || '없음'}</dd></div><div><dt>실제 종료일</dt><dd>{p.actualEndDate}</dd></div><div><dt>평가 등록 여부</dt><dd>{p.hasEvaluation ? '등록됨 · 일자 및 중단 변경 제한' : '미등록'}</dd></div></dl></section>
      <div className="form-actions"><Link className="button ghost" to={`/evaluations/new?projectId=${encodeURIComponent(p.projectId)}`}>평가 등록</Link><Link className="button ghost" to={`/evaluations/results?projectId=${encodeURIComponent(p.projectId)}`}>평가 결과</Link></div>
      {editing && <ProjectEditForm project={p} busy={busy} onClose={() => setEditing(false)} onSave={(body) => change('', 'PUT', body, '프로젝트를 수정했습니다.')} />}
      {(p.suspendDate || (p.startDate <= today && today <= p.endDate)) && <SuspensionForm key={`${p.projectId}:${p.suspendDate || ''}`} project={p} today={today} busy={busy}
        onSave={(suspendDate) => change('/suspension', p.suspendDate ? 'PATCH' : 'POST', { suspendDate }, '중단 정보를 저장했습니다. 투입 이력을 확인해 주세요.')}
        onCancel={() => change('/suspension', 'DELETE', null, '중단을 취소했습니다. 필요한 투입은 직접 복원해 주세요.')} />}
      <RemoteState resource={assignments}>{assignments.data && <AssignmentsTable data={assignments.data} />}</RemoteState>
    </>}</RemoteState>
  </section>
}
