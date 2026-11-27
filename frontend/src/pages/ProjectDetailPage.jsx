import { useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import AssignmentsTable from '../components/AssignmentsTable'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { api } from '../services/api'
import { STATUSES, todaySeoul } from '../services/domain'
import { projectUpdateError, suspensionError } from '../services/projectActions'

function ProjectEditForm({ project, busy, onSave, onClose }) {
  const customers = useResource('/customers')
  const [error, setError] = useState('')
  function submit(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    if (!values.customerId) { setError('고객사를 선택해 주세요.'); return }
    const body = { ...values, projectName: values.projectName.trim(), customerId: Number(values.customerId) }
    const invalid = projectUpdateError(body, project)
    setError(invalid)
    if (!invalid) onSave(body)
  }
  return <section className="panel form-panel"><h2>프로젝트 수정</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <RemoteState resource={customers}><form onSubmit={submit}><fieldset disabled={busy || !customers.data?.length}>
      <label className="field">프로젝트명<input name="projectName" defaultValue={project.projectName} required maxLength={100} /></label>
      <label className="field">고객사{customers.data && <SearchSelect items={customers.data} getKey={(c) => String(c.customerId)} getLabel={(c) => c.customerName} placeholder="고객사 이름 또는 번호로 검색" name="customerId" defaultValue={String(project.customerId)} />}</label>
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
  return <section className="panel side-panel"><h2>{suspended ? '중단 관리' : '프로젝트 중단'}</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}
    {project.hasEvaluation ? <p className="side-text">평가가 등록되어 중단일 변경과 중단 취소가 제한됩니다.</p> : <>
      {editableDate ? <form className="inline-form" onSubmit={submit}><fieldset disabled={busy}>
        <label className="field">중단일<input name="suspendDate" type="date" defaultValue={initialDate} min={today > project.startDate ? today : project.startDate} max={project.endDate} required /></label>
        <button className="button danger">{suspended ? '중단일 변경' : '중단 처리'}</button>
      </fieldset></form> : <p className="side-text">프로젝트 종료일이 지나 중단일을 새로 지정할 수 없습니다.</p>}
      {suspended && <button className="button ghost full" disabled={busy} onClick={() => { if (window.confirm('프로젝트 중단을 취소하시겠습니까? 이전에 삭제되거나 단축된 투입은 자동 복원되지 않습니다.')) onCancel() }}>중단 취소</button>}
    </>}
    <p className="help-text side-note">중단일 이후 시작하는 투입은 삭제되고, 중단일을 넘는 투입은 종료일이 단축됩니다. 중단일 변경·취소 시 자동 복원되지 않습니다.</p>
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
  const suspendable = p && (p.suspendDate || (p.startDate <= today && today <= p.endDate))
  return <section className="content-page">
    {error && <p className="form-message error" role="alert">{error}</p>}
    {notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={project}>{p && <>
      <PageHeader breadcrumb={<><Link to="/projects">프로젝트 관리</Link><span>/</span><span>{p.projectId}</span></>} eyebrow={p.projectId} title={p.projectName}
        description={`${p.customerName} · ${p.startDate} ~ ${p.endDate}`}
        actions={<><span className={`status-chip ${p.status}`}>{STATUSES[p.status]}</span><button className="button ghost" disabled={busy} onClick={() => setEditing(!editing)}>{editing ? '수정 닫기' : '프로젝트 수정'}</button>{p.startDate > today && <button className="button danger" onClick={cancelProject} disabled={busy}>등록 취소</button>}<Link className="button primary" to={`/projects/${p.projectId}/assignments`}>인력 배정 관리</Link></>} />
      <section className="panel fact-strip">{[['고객사', p.customerName], ['계획 기간', `${p.startDate} ~ ${p.endDate}`], ['중단일', p.suspendDate || '없음'], ['실제 종료일', p.actualEndDate], ['현재 투입 인원', assignments.data ? `${assignments.data.currentHeadcount}명` : '—']].map(([label, value]) => <div key={label}><span>{label}</span><strong>{value}</strong></div>)}</section>
      {editing && <ProjectEditForm project={p} busy={busy} onClose={() => setEditing(false)} onSave={(body) => change('', 'PUT', body, '프로젝트를 수정했습니다.')} />}
      <div className="dash-grid">
        <RemoteState resource={assignments}>{assignments.data && <AssignmentsTable data={assignments.data} />}</RemoteState>
        <aside className="dash-side">
          <section className="panel side-panel"><h2>프로젝트 평가 <small>{p.hasEvaluation ? '등록됨' : '미등록'}</small></h2>
            <p className="side-text">{p.hasEvaluation ? '평가가 등록되어 프로젝트 기간과 중단일은 변경할 수 없습니다.' : '실제 종료일 다음 날부터 참여자가 동료·PM·고객평가를 등록할 수 있습니다.'}</p>
            <div className="button-row"><Link className="button ghost compact" to={`/evaluations/new?projectId=${encodeURIComponent(p.projectId)}`}>평가 등록</Link><Link className="button ghost compact" to={`/evaluations/results?projectId=${encodeURIComponent(p.projectId)}`}>평가 결과</Link></div>
          </section>
          {suspendable && <SuspensionForm key={`${p.projectId}:${p.suspendDate || ''}`} project={p} today={today} busy={busy}
            onSave={(suspendDate) => change('/suspension', p.suspendDate ? 'PATCH' : 'POST', { suspendDate }, '중단 정보를 저장했습니다. 투입 이력을 확인해 주세요.')}
            onCancel={() => change('/suspension', 'DELETE', null, '중단을 취소했습니다. 필요한 투입은 직접 복원해 주세요.')} />}
        </aside>
      </div>
    </>}</RemoteState>
  </section>
}
