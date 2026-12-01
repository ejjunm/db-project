import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { api } from '../services/api'
import { SKILL_CATEGORIES, skillNameError } from '../services/employeeForms'

// One pending request. HR tidies the name/category and approves it, merges it into an existing skill
// (e.g. '자바스크립트' → 'JavaScript'), or rejects it.
function RequestRow({ request, approved, busy, onAction }) {
  const [skillName, setSkillName] = useState(request.skillName)
  const [category, setCategory] = useState(request.category)
  const [target, setTarget] = useState('')
  const targetSkill = approved.find((skill) => String(skill.skillId) === target)
  function approve() {
    const invalid = skillNameError(skillName)
    if (invalid) { onAction(null, invalid); return }
    if (window.confirm(`'${skillName.trim()}'(${category})을 승인해 전 직원 기술 목록에 공개하시겠습니까?`)) {
      onAction(() => api(`/skills/${request.skillId}`, { method: 'PATCH', body: { skillName: skillName.trim(), category, approve: true } }), `'${skillName.trim()}'을 승인했습니다.`)
    }
  }
  function merge() {
    if (!targetSkill || !window.confirm(`'${request.skillName}'을 '${targetSkill.skillName}'으로 병합하시겠습니까? 등록한 직원 ${request.holderCount}명의 기술이 '${targetSkill.skillName}'으로 바뀝니다.`)) return
    onAction(async () => {
      const result = await api(`/skills/${request.skillId}/merge`, { method: 'POST', body: { targetSkillId: targetSkill.skillId } })
      return `'${request.skillName}'을 '${targetSkill.skillName}'으로 병합했습니다 (새로 옮긴 직원 ${result.movedCount}명).`
    })
  }
  function reject() {
    if (window.confirm(`'${request.skillName}' 요청을 반려하시겠습니까? 등록한 직원 ${request.holderCount}명의 프로필에서도 빠집니다.`)) {
      onAction(() => api(`/skills/${request.skillId}`, { method: 'DELETE' }), `'${request.skillName}' 요청을 반려했습니다.`)
    }
  }
  return <article className="request-card">
    <header><div><strong>{request.skillName}</strong><span>{request.requestedByName ? `${request.requestedByName} · ${request.requestedByJobGroup}` : '요청자 없음'} · {request.createdAt} 요청 · 등록 {request.holderCount}명</span></div></header>
    <fieldset disabled={busy}>
      <div className="request-grid">
        <label className="field">기술명<input value={skillName} maxLength={30} onChange={(event) => setSkillName(event.target.value)} /></label>
        <label className="field">분류<select value={category} onChange={(event) => setCategory(event.target.value)}>{SKILL_CATEGORIES.map((item) => <option key={item}>{item}</option>)}</select></label>
        <div className="request-action"><button type="button" className="button primary" onClick={approve}>승인</button></div>
      </div>
      <div className="request-grid">
        <label className="field">같은 기술이 이미 있다면<SearchSelect items={approved} value={target} onChange={setTarget} placeholder="병합할 기존 기술 검색"
          getKey={(skill) => String(skill.skillId)} getLabel={(skill) => skill.skillName} getDetail={(skill) => skill.category} /></label>
        <div className="request-action"><button type="button" className="button ghost" disabled={!targetSkill} onClick={merge}>병합</button><button type="button" className="button danger" onClick={reject}>반려</button></div>
      </div>
    </fieldset>
  </article>
}

export default function SkillManagementPage() {
  const requests = useResource('/skills/requests')
  const catalog = useResource('/skills')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [formVersion, setFormVersion] = useState(0)

  async function run(action, message) {
    setError(''); setNotice('')
    if (!action) { setError(message); return }
    setBusy(true)
    try {
      const result = await action()
      setNotice(typeof result === 'string' ? result : message)
      requests.reload(); catalog.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  function create(event) {
    event.preventDefault()
    const form = Object.fromEntries(new FormData(event.currentTarget))
    const invalid = skillNameError(form.skillName)
    if (invalid) { setError(invalid); setNotice(''); return }
    run(async () => {
      await api('/skills', { method: 'POST', body: { skillName: form.skillName.trim(), category: form.category } })
      setFormVersion((version) => version + 1)
    }, `'${form.skillName.trim()}'을 추가했습니다.`)
  }
  const byCategory = SKILL_CATEGORIES.map((category) => [category, (catalog.data || []).filter((skill) => skill.category === category)])

  return <section className="content-page">
    <PageHeader eyebrow="SKILL CATALOG" title="기술 관리" description="직원이 요청한 기술을 검토해 공용 기술 목록에 올립니다. 같은 기술이 여러 이름으로 생기면 투입 인력 검색이 어려워지므로, 이미 있는 기술이면 병합해 주세요." />
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <div className="split-2">
      <section className="panel form-panel"><h2>검토 대기 {requests.data && <small className="count">{requests.data.length}건</small>}</h2>
        <p className="help-text">요청한 직원의 프로필에는 이미 '검토중'으로 보이고, 다른 직원의 기술 선택 목록과 투입 인력 기술 검색에는 승인 후에 나타납니다.</p>
        <RemoteState resource={requests}><RemoteState resource={catalog}>
          {requests.data?.map((request) => <RequestRow key={request.skillId} request={request} approved={catalog.data || []} busy={busy} onAction={run} />)}
          {requests.data?.length === 0 && <p className="empty-line">검토할 기술 요청이 없습니다.</p>}
        </RemoteState></RemoteState>
      </section>
      <div className="stack">
        <form className="panel form-panel" key={formVersion} onSubmit={create}><h2>기술 직접 추가</h2><fieldset disabled={busy}>
          <div className="form-grid">
            <label className="field">기술명<input name="skillName" maxLength={30} required /></label>
            <label className="field">분류<select name="category">{SKILL_CATEGORIES.map((item) => <option key={item}>{item}</option>)}</select></label>
          </div>
          <p className="help-text">대소문자·띄어쓰기만 다른 이름(예: Spring Boot / springboot)은 같은 기술로 보고 막습니다.</p>
          <div className="form-actions"><button className="button primary">추가</button></div>
        </fieldset></form>
        <RemoteState resource={catalog}><section className="panel side-panel"><h2>승인된 기술 <small>{catalog.data?.length ?? 0}개</small></h2>
          {byCategory.filter(([, skills]) => skills.length).map(([category, skills]) => <div className="catalog-group" key={category}>
            <h3>{category} <small>{skills.length}</small></h3>
            <ul className="skill-list">{skills.map((skill) => <li key={skill.skillId}>{skill.skillName}</li>)}</ul>
          </div>)}
        </section></RemoteState>
      </div>
    </div>
  </section>
}
