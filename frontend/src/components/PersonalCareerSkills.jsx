import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from './RemoteState'
import SearchSelect from './SearchSelect'
import { api } from '../services/api'
import { careerError, sameSkillName, SKILL_CATEGORIES, skillNameError } from '../services/employeeForms'

export function PersonalCareers({ resource, hireDate, onChanged }) {
  const [editing, setEditing] = useState(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [formVersion, setFormVersion] = useState(0)
  async function save(event) {
    event.preventDefault()
    if (busy || !resource.data || !hireDate) return
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const body = { ...values, companyName: values.companyName.trim(), roleDescription: values.roleDescription.trim(), workDescription: values.workDescription.trim() }
    setNotice(''); setError('')
    const invalid = careerError(body, hireDate, resource.data.careers, editing?.careerId)
    if (invalid) { setError(invalid); return }
    setBusy(true)
    try {
      await api(editing ? `/me/careers/${editing.careerId}` : '/me/careers', { method: editing ? 'PUT' : 'POST', body })
      setNotice(editing ? '경력을 수정했습니다.' : '경력을 등록했습니다.')
      setEditing(null); setFormVersion((version) => version + 1); resource.reload(); onChanged()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function remove(career) {
    if (busy || !window.confirm(`${career.companyName} 경력을 삭제하시겠습니까?`)) return
    setBusy(true); setNotice(''); setError('')
    try {
      await api(`/me/careers/${career.careerId}`, { method: 'DELETE' })
      setNotice('경력을 삭제했습니다.')
      if (editing?.careerId === career.careerId) setEditing(null)
      setFormVersion((version) => version + 1); resource.reload(); onChanged()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  return <section className="panel form-panel"><h2>입사 전 경력{resource.data && ` · ${resource.data.priorCareer}`}</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={resource}>{resource.data && <>
      {resource.data.careers.map((career) => <article className="record-card" key={career.careerId}><h3>{career.companyName}</h3><p>{career.startDate} ~ {career.endDate} · {career.roleDescription || '직무 미입력'}</p><p className="wrap-cell">{career.workDescription}</p><button type="button" className="button ghost compact" disabled={busy} onClick={() => { setEditing(career); setError(''); setNotice('') }}>경력 수정</button> <button type="button" className="delete-button" disabled={busy} onClick={() => remove(career)} aria-label={`${career.companyName} 경력 삭제`}>삭제</button></article>)}
      {!resource.data.careers.length && <p>등록된 경력이 없습니다.</p>}
    </>}</RemoteState>
    <form key={`${editing?.careerId || 'new'}:${formVersion}`} onSubmit={save}>
      <h3>{editing ? `${editing.companyName} 경력 수정` : '경력 추가'}</h3>
      <p className="help-text">현재 회사 입사일({hireDate || '조회 중'}) 이전 경력을 입력해 주세요. 경력 간 기간은 겹칠 수 없습니다.</p>
      <fieldset disabled={busy || resource.loading || !!resource.error || !hireDate}>
        <label className="field">회사명<input name="companyName" defaultValue={editing?.companyName || ''} required maxLength={100} /></label>
        <div className="form-grid"><label className="field">경력 시작일<input name="startDate" type="date" defaultValue={editing?.startDate || ''} required /></label><label className="field">경력 종료일<input name="endDate" type="date" defaultValue={editing?.endDate || ''} required /></label></div>
        <label className="field">직무<input name="roleDescription" defaultValue={editing?.roleDescription || ''} maxLength={100} /></label>
        <label className="field">업무 내용<textarea name="workDescription" defaultValue={editing?.workDescription || ''} maxLength={1000} rows={3} /></label>
        <div className="form-actions"><button className="button primary">{busy ? '저장 중…' : editing ? '경력 수정 저장' : '경력 등록'}</button>{editing && <button type="button" className="button ghost" onClick={() => { setEditing(null); setError('') }}>수정 취소</button>}</div>
      </fieldset>
    </form>
  </section>
}

// A skill that is not in the company list yet. It shows on the requester's profile right away as '검토중'
// and joins the shared list once HR approves it. A name that already exists (ignoring case/spaces) is linked instead.
function SkillRequestForm({ catalog, busy, onRequest }) {
  const [name, setName] = useState('')
  const existing = name.trim() ? catalog.find((item) => sameSkillName(item.skillName, name.trim())) : null
  function submit(event) {
    event.preventDefault()
    const form = Object.fromEntries(new FormData(event.currentTarget))
    onRequest({ skillName: form.skillName.trim().replace(/\s+/g, ' '), category: form.category }, () => setName(''))
  }
  return <form className="request-form" onSubmit={submit}><h3>목록에 없는 기술 요청</h3>
    <fieldset disabled={busy}>
      <div className="form-grid">
        <label className="field">기술명<input name="skillName" value={name} onChange={(event) => setName(event.target.value)} maxLength={30} placeholder="예: CapCut, Next.js" required /></label>
        <label className="field">분류<select name="category">{SKILL_CATEGORIES.map((item) => <option key={item}>{item}</option>)}</select></label>
      </div>
      {existing ? <p className="field-status ok">이미 목록에 있는 '{existing.skillName}'({existing.category})입니다. 요청하면 그 기술이 바로 추가됩니다.</p>
        : <p className="help-text">요청한 기술은 내 프로필에 '검토중'으로 바로 표시되고, 인사 담당자가 승인하면 전 직원 목록에 공개됩니다. 검토 대기 요청은 3건까지 둘 수 있습니다.</p>}
      <div className="form-actions"><button className="button ghost">{existing ? '기존 기술 추가' : '기술 요청'}</button></div>
    </fieldset>
  </form>
}

export function PersonalSkills({ profile }) {
  const [category, setCategory] = useState('')
  const [selected, setSelected] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const catalog = useResource('/skills')
  const skills = profile.data?.skills || []
  const available = catalog.data?.filter((item) => (!category || item.category === category) && !skills.some((skill) => skill.skillId === item.skillId)) || []
  async function request(body, done) {
    if (busy) return
    const invalid = skillNameError(body.skillName)
    if (invalid) { setError(invalid); setNotice(''); return }
    setBusy(true); setError(''); setNotice('')
    try {
      const result = await api('/me/skills/requests', { method: 'POST', body })
      setNotice(result.existing ? `이미 있는 '${result.skillName}'을 보유 기술에 추가했습니다.`
        : `'${result.skillName}'을 요청했습니다. 인사 담당자 검토 후 전 직원 목록에 공개됩니다.`)
      done(); profile.reload(); catalog.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function change(skill = null) {
    if (busy || profile.loading || profile.error) return
    if (skill && !window.confirm(`${skill.skillName}을 보유 기술에서 삭제하시겠습니까?`)) return
    if (!skill && !available.some((item) => String(item.skillId) === selected)) return
    setBusy(true); setError(''); setNotice('')
    try {
      await api(skill ? `/me/skills/${skill.skillId}` : '/me/skills', { method: skill ? 'DELETE' : 'POST', ...(!skill ? { body: { skillId: Number(selected) } } : {}) })
      setSelected(''); setNotice(skill ? '보유 기술을 삭제했습니다.' : '보유 기술을 추가했습니다.'); profile.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  return <section className="panel form-panel"><h2>보유 기술 관리</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={profile}><ul className="skill-list">{skills.map((skill) => <li key={skill.skillId} className={skill.status === '검토중' ? 'pending' : undefined}><span>{skill.skillName} · {skill.category}</span>{skill.status === '검토중' && <em className="pending-tag">검토중</em>} <button type="button" className="button ghost compact" disabled={busy} onClick={() => change(skill)} aria-label={`${skill.skillName} 삭제`}>삭제</button></li>)}</ul>{profile.data && !skills.length && <p>등록된 보유 기술이 없습니다.</p>}</RemoteState>
    <label className="field">기술 분류<select value={category} disabled={busy} onChange={(event) => { setCategory(event.target.value); setSelected('') }}><option value="">전체</option>{SKILL_CATEGORIES.map((item) => <option key={item}>{item}</option>)}</select></label>
    <RemoteState resource={catalog}><form onSubmit={(event) => { event.preventDefault(); change() }}><fieldset disabled={busy || profile.loading || !!profile.error || !available.length}>
      <label className="field">추가할 기술<SearchSelect items={available} value={selected} onChange={setSelected} placeholder="기술명으로 검색"
        getKey={(item) => String(item.skillId)} getLabel={(item) => item.skillName} getDetail={(item) => item.category}
        noMatch="목록에 없는 기술입니다. 아래에서 요청해 주세요." /></label><button className="button primary">기술 추가</button>
    </fieldset>{catalog.data && !available.length && <p>선택한 분류에 추가할 기술이 없습니다.</p>}
    </form>
    <SkillRequestForm catalog={catalog.data || []} busy={busy || profile.loading || !!profile.error} onRequest={request} /></RemoteState>
  </section>
}
