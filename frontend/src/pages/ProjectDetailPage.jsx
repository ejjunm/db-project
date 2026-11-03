import { useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import AssignmentsTable from '../components/AssignmentsTable'
import { api } from '../services/api'
import { STATUSES, todaySeoul } from '../services/domain'

export default function ProjectDetailPage() {
  const { projectId } = useParams()
  const project = useResource(`/projects/${encodeURIComponent(projectId)}`)
  const assignments = useResource(`/projects/${encodeURIComponent(projectId)}/assignments?current=false`)
  const navigate = useNavigate()
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  async function cancelProject() {
    if (busy || !window.confirm('프로젝트와 연결된 투입 정보를 취소하시겠습니까?')) return
    setBusy(true); setError('')
    try { await api(`/projects/${encodeURIComponent(projectId)}`, { method: 'DELETE' }); navigate('/projects', { replace: true }) }
    catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const p = project.data
  return <section className="content-page"><div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link> / 상세</div>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <RemoteState resource={project}>{p && <>
      <div className="page-header"><div><p className="eyebrow">{p.projectId}</p><h1>{p.projectName}</h1></div><div className="header-actions"><span className="status-chip">{STATUSES[p.status]}</span><Link className="button primary" to={`/projects/${p.projectId}/assignments`}>인력 배정 관리</Link>{p.startDate > todaySeoul() && <button className="button danger" onClick={cancelProject} disabled={busy}>프로젝트 취소</button>}</div></div>
      <section className="panel detail-card"><dl className="detail-list"><div><dt>고객사</dt><dd>{p.customerName}</dd></div><div><dt>기간</dt><dd>{p.startDate} ~ {p.endDate}</dd></div><div><dt>중단일</dt><dd>{p.suspendDate || '없음'}</dd></div><div><dt>실제 종료일</dt><dd>{p.actualEndDate}</dd></div><div><dt>평가 등록 여부</dt><dd>{p.hasEvaluation ? '등록됨 · 일자 및 중단 변경 제한' : '미등록'}</dd></div></dl></section>
      <RemoteState resource={assignments}>{assignments.data && <AssignmentsTable data={assignments.data} />}</RemoteState>
    </>}</RemoteState>
  </section>
}
