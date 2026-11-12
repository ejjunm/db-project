import { useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import { api } from '../services/api'
import { EVALUATION_TYPES, todaySeoul } from '../services/domain'
import { evaluatedTargets, evaluationError, evaluationOpenDate, evaluationPayload, evaluationProjects, evaluationTypesFor } from '../services/evaluations'

function EvaluationForm({ projectId, members, user, written }) {
  const types = evaluationTypesFor(members, user.employeeId)
  const [type, setType] = useState(types[0] || '')
  const [target, setTarget] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const customer = type === '고객'
  const contacts = useResource(customer && types.includes('고객') ? `/projects/${encodeURIComponent(projectId)}/customer-contacts` : null)
  const targets = members.filter((member) => customer || member.employeeId !== user.employeeId)
  const done = evaluatedTargets(written.data || [], projectId, type)
  const doneCount = targets.filter((member) => done.has(member.employeeId)).length

  async function submit(event) {
    event.preventDefault()
    if (busy) return
    setError(''); setNotice('')
    const form = event.currentTarget
    const body = evaluationPayload(Object.fromEntries(new FormData(form)))
    const invalid = evaluationError(body, members, user.employeeId)
    if (invalid) { setError(invalid); return }
    if (customer && !contacts.data?.some((contact) => contact.contactId === body.evaluatorContactId)) {
      setError('프로젝트 발주처의 담당자를 선택해 주세요.'); return
    }
    if (!window.confirm('평가를 등록하시겠습니까? 등록한 평가는 화면에서 수정하거나 삭제할 수 없습니다.')) return
    setBusy(true)
    try {
      await api(`/projects/${encodeURIComponent(projectId)}/evaluations`, { method: 'POST', body })
      form.reset(); setTarget(''); written.reload()
      setNotice(customer && body.evaluateeEmployeeId === user.employeeId
        ? '고객평가를 등록했습니다. 본인이 받은 평가는 내 평가 목록에 표시되지 않습니다.'
        : '평가를 등록했습니다. 내가 작성·입력한 평가에서 확인할 수 있습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }

  if (types.length === 0) return <p className="form-message" role="status">이 프로젝트의 참여자만 평가를 등록할 수 있습니다. 경영진 권한만으로는 등록할 수 없습니다.</p>
  return <form className="panel form-panel" onSubmit={submit}>
    <h2>2. {projectId} 평가 입력</h2>
    <p className="help-text">프로젝트 실제 종료일 다음 날부터 등록할 수 있습니다. 평가자와 대상자는 재직 중이어야 하며, 이미 등록한 같은 유형·평가자·대상의 평가는 중복 등록할 수 없습니다.</p>
    {error && <p className="form-message error" role="alert">{error}</p>}
    {notice && <div className="form-message success" role="status">{notice} <Link to="/evaluations/me">내 평가 보기 →</Link></div>}
    <fieldset disabled={busy}>
      <label className="field">평가 유형<select name="evaluationType" value={type} onChange={(event) => { setType(event.target.value); setTarget(''); setError(''); setNotice('') }}>
        {types.map((value) => <option key={value} value={value}>{EVALUATION_TYPES[value]}</option>)}
      </select></label>
      {customer && <RemoteState resource={contacts}>
        <label className="field">평가한 고객사 담당자<select name="evaluatorContactId" defaultValue="" required>
          <option value="" disabled>담당자를 선택해 주세요</option>
          {contacts.data?.map((contact) => <option key={contact.contactId} value={contact.contactId}>{contact.contactName}</option>)}
        </select></label>
        {contacts.data?.length === 0 && <p className="form-message" role="status">등록된 발주처 담당자가 없습니다. 경영진에게 고객사 담당자 등록을 요청해 주세요.</p>}
        <p className="help-text">고객의 평가를 프로젝트 PM이 대신 입력합니다. 고객이 PM을 평가한 내용도 입력할 수 있습니다.</p>
      </RemoteState>}
      <label className="field">평가 대상<select name="evaluateeEmployeeId" value={target} onChange={(event) => setTarget(event.target.value)} required>
        <option value="" disabled>프로젝트 참여자를 선택해 주세요</option>
        {targets.map((member) => <option key={member.employeeId} value={member.employeeId} disabled={!customer && done.has(member.employeeId)}>{member.employeeName} · {member.employeeId} · {member.roles.join(', ') || '참여자'}{done.has(member.employeeId) ? (customer ? ` · 고객평가 ${done.get(member.employeeId)}건 입력됨` : ' · 평가 완료') : ''}</option>)}
      </select></label>
      {targets.length === 0 && <p className="help-text">평가할 수 있는 다른 참여자가 없습니다.</p>}
      {targets.length > 0 && !customer && <p className="help-text">이 유형으로 {targets.length}명 중 {doneCount}명을 평가했습니다.{doneCount === targets.length ? ' 모든 대상을 평가했습니다.' : ''}</p>}
      <div className="form-grid">
        <div><label className="field">업무 수행 점수<select name="workScore" defaultValue="" required><option value="" disabled>점수 선택</option>{[1, 2, 3, 4, 5].map((score) => <option key={score} value={score}>{score}점</option>)}</select></label>
          <label className="field">업무 수행 의견 (선택)<textarea name="workComment" rows={5} maxLength={1000} placeholder="1000자 이내" /></label></div>
        <div><label className="field">의사소통 점수<select name="commScore" defaultValue="" required><option value="" disabled>점수 선택</option>{[1, 2, 3, 4, 5].map((score) => <option key={score} value={score}>{score}점</option>)}</select></label>
          <label className="field">의사소통 의견 (선택)<textarea name="commComment" rows={5} maxLength={1000} placeholder="1000자 이내" /></label></div>
      </div>
      <button className="button primary" disabled={!targets.length || (!customer && doneCount === targets.length) || (customer && (contacts.loading || Boolean(contacts.error) || !contacts.data?.length))}>{busy ? '등록 중…' : '평가 등록'}</button>
    </fieldset>
  </form>
}

function ProjectEvaluation({ projectId, user }) {
  const members = useResource(`/projects/${encodeURIComponent(projectId)}/members`)
  // Display only: if this fails the form still works and the server rejects duplicates.
  const written = useResource('/evaluations/me')
  return <RemoteState resource={members}>{members.data && <EvaluationForm projectId={projectId} members={members.data} user={user} written={written} />}</RemoteState>
}

export default function EvaluationCreatePage({ user }) {
  const [params, setParams] = useSearchParams()
  const projectId = params.get('projectId') || ''
  const history = useResource('/history/me')
  const projects = evaluationProjects(history.data || [], todaySeoul())
  const pending = projects.find((project) => project.projectId === projectId && !project.open)
  const validProject = /^P[0-9]{7}$/.test(projectId)
  function selectProject(event) {
    event.preventDefault()
    const value = new FormData(event.currentTarget).get('projectId').trim()
    setParams(value ? { projectId: value } : {})
  }
  return <section className="content-page narrow-page">
    <PageHeader eyebrow="EVALUATION" title="평가 작성" description="참여한 프로젝트의 구성원을 업무 수행과 의사소통 두 항목으로 평가합니다." actions={<Link className="button ghost" to="/evaluations/me">내가 작성한 평가</Link>} />
    <form className="panel form-panel" onSubmit={selectProject} key={`selector:${projectId}`}>
      <h2>1. 프로젝트 선택</h2><label className="field">프로젝트 번호<input name="projectId" list="evaluation-project-options" defaultValue={projectId} pattern="P[0-9]{7}" maxLength={8} placeholder="P2026001" required /></label>
      <datalist id="evaluation-project-options">{projects.map((project) => <option key={project.projectId} value={project.projectId}>{project.projectName} · {project.open ? '평가 가능' : `${evaluationOpenDate(project.actualEndDate)}부터 평가`}</option>)}</datalist>
      <p className="help-text">내 참여 이력의 프로젝트를 선택하거나 프로젝트 번호를 입력해 주세요. 실제 종료일이 지난 프로젝트만 평가할 수 있습니다.</p>
      <RemoteState resource={history}>{history.data?.length === 0 && <p className="help-text">조회된 투입 이력이 없습니다. 프로젝트 번호를 알고 있다면 직접 입력할 수 있습니다.</p>}</RemoteState>
      <div className="form-actions"><button className="button primary">참여자 조회</button></div>
    </form>
    {projectId && !validProject && <p className="form-message error" role="alert">프로젝트 번호는 P와 숫자 7자리로 입력해 주세요.</p>}
    {validProject && !history.loading && (pending
      ? <p className="form-message" role="status">{pending.projectName}({pending.projectId})는 실제 종료일이 {pending.actualEndDate}이라 {evaluationOpenDate(pending.actualEndDate)}부터 평가할 수 있습니다.</p>
      : <ProjectEvaluation key={`evaluation:${projectId}`} projectId={projectId} user={user} />)}
  </section>
}
