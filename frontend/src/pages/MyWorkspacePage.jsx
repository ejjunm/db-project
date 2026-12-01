import { useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import Icon from '../components/Icon'
import { PersonalCareers, PersonalSkills } from '../components/PersonalCareerSkills'
import { api } from '../services/api'
import { authLabel, sessionUser } from '../services/auth'
import { EDUCATIONS, EVALUATION_TYPES, passwordError, todaySeoul } from '../services/domain'
import { canEvaluate, evaluationOpenDate } from '../services/evaluations'

const TABS = [['info', '기본 정보'], ['skills', '보유 기술'], ['careers', '입사 전 경력'], ['password', '비밀번호']]

function Profile({ user, onUserChange }) {
  const profile = useResource('/me')
  const careers = useResource('/me/careers')
  const [params, setParams] = useSearchParams()
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [busy, setBusy] = useState(false)
  const tab = TABS.some(([key]) => key === params.get('tab')) ? params.get('tab') : 'info'
  async function save(event, password = false) {
    event.preventDefault()
    if (busy) return
    const form = event.currentTarget
    const body = Object.fromEntries(new FormData(form))
    setNotice(''); setError('')
    if (password) {
      const invalid = passwordError(body.newPassword)
      if (invalid) { setError(invalid); return }
      if (body.newPassword !== body.confirmation) { setError('비밀번호가 일치하지 않습니다.'); return }
      delete body.confirmation
    } else {
      body.employeeName = body.employeeName.trim()
      if (!body.employeeName) { setError('이름을 입력해 주세요.'); return }
    }
    setBusy(true)
    try {
      const result = await api(password ? '/me/password' : '/me', { method: 'PATCH', body })
      if (password) form.reset()
      else { onUserChange(sessionUser(result)); profile.reload() }
      setNotice(password ? '비밀번호를 변경했습니다.' : '정보를 저장했습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  function selectTab(key) { setError(''); setNotice(''); setParams(key === 'info' ? {} : { tab: key }, { replace: true }) }
  const p = profile.data
  return <section className="content-page medium-page">
    <PageHeader eyebrow="MY PROFILE" title="내 정보·경력" description="인사 등록 정보를 확인하고, 입사 전 경력과 보유 기술을 관리합니다." />
    <RemoteState resource={profile}>{p && <section className="panel profile-card">
      <span className="profile-avatar" aria-hidden="true">{p.employeeName.charAt(0)}</span>
      <div className="profile-name"><h2>{p.employeeName}</h2><p>{p.employeeId} · {p.loginId}</p></div>
      <dl className="profile-facts">{[['직군', p.jobGroup], ['기술등급', p.techGrade || '미정'], ['총 경력', p.totalCareer || '—'], ['권한', authLabel(p.authLevel)]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value}</dd></div>)}</dl>
    </section>}</RemoteState>
    <div className="tabs" role="tablist" aria-label="내 정보 메뉴">{TABS.map(([key, label]) => <button key={key} type="button" role="tab" aria-selected={tab === key} className={tab === key ? 'active' : ''} onClick={() => selectTab(key)}>{label}</button>)}</div>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    {tab === 'info' && <RemoteState resource={profile}>{p && <div className="split-2">
      <section className="panel"><div className="panel-heading"><h2>인사 정보</h2></div>
        <dl className="detail-list">{[['직원번호', p.employeeId], ['이메일', p.loginId], ['주민등록번호', p.rrn], ['입사일', p.hireDate], ['최종 학력', p.finalEducation], ['직군', p.jobGroup], ['기술등급', p.techGrade], ['재직 상태', p.employmentStatus]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || '—'}</dd></div>)}</dl>
      </section>
      <form className="panel form-panel" onSubmit={save} key={`${p.employeeName}:${p.finalEducation}`}><h2>기본 정보 수정</h2><fieldset disabled={busy}>
        <label className="field">이름<input name="employeeName" defaultValue={p.employeeName || user.name} maxLength={50} required /></label>
        <label className="field">최종 학력<select name="finalEducation" defaultValue={p.finalEducation}>{EDUCATIONS.map((e) => <option key={e}>{e}</option>)}</select></label>
        <p className="help-text">입사일·직군·기술등급과 주민등록번호 변경은 인사 담당자에게 요청해 주세요.</p>
        <div className="form-actions"><button className="button primary">저장</button></div>
      </fieldset></form>
    </div>}</RemoteState>}
    {tab === 'skills' && <PersonalSkills profile={profile} />}
    {tab === 'careers' && <PersonalCareers resource={careers} hireDate={p?.hireDate || user.hireDate} onChanged={profile.reload} />}
    {tab === 'password' && <form className="panel form-panel narrow-form" onSubmit={(event) => save(event, true)}><h2>비밀번호 변경</h2><fieldset disabled={busy}>
      <label className="field">현재 비밀번호<input name="currentPassword" type="password" autoComplete="current-password" required /></label>
      <label className="field">새 비밀번호<input name="newPassword" type="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label>
      <p className="help-text field-hint">영문·숫자·특수문자 포함 8~64자, 공백 제외</p>
      <label className="field">새 비밀번호 확인<input name="confirmation" type="password" autoComplete="new-password" required /></label>
      <div className="form-actions"><button className="button primary">비밀번호 변경</button></div>
    </fieldset></form>}
  </section>
}

function Records({ mode }) {
  const history = mode === 'history'
  const resource = useResource(history ? '/history/me' : '/evaluations/me')
  const today = todaySeoul()
  const header = history
    ? <PageHeader eyebrow="MY HISTORY" title="내 참여 이력" description="내가 참여한 프로젝트와 직무, 투입 기간입니다. 평가할 수 있는 프로젝트는 평가 열에서 바로 작성할 수 있습니다." />
    : <PageHeader eyebrow="MY EVALUATIONS" title="내가 작성한 평가" description="내가 작성했거나 PM으로서 대신 입력한 평가입니다. 등록한 평가는 화면에서 수정·삭제할 수 없습니다." actions={<Link className="button primary" to="/evaluations/new"><Icon name="pen" />평가 작성</Link>} />
  // A project can have several assignment rows; show its evaluation action only once.
  const seen = new Set()
  function evaluationCell(row) {
    if (seen.has(row.projectId)) return null
    seen.add(row.projectId)
    return canEvaluate(row.projectActualEndDate, today)
      ? <Link to={`/evaluations/new?projectId=${encodeURIComponent(row.projectId)}`}>평가 작성 →</Link>
      : <span className="muted-note">{evaluationOpenDate(row.projectActualEndDate)}부터</span>
  }
  return <section className="content-page">{header}
    <RemoteState resource={resource}><div className="panel table-panel"><div className="panel-heading"><h2>{history ? '참여 이력' : '평가 내역'} · {resource.data?.length ?? 0}건</h2></div><div className="table-scroll"><table><thead><tr><th>프로젝트</th>{history ? <><th>직무</th><th>투입 기간</th><th>평가</th></> : <><th>유형</th><th>대상</th><th>업무 평가</th><th>소통 평가</th><th>평가일</th></>}</tr></thead><tbody>
      {resource.data?.map((row) => <tr key={history ? row.assignmentId : row.evaluationId}><td><strong>{row.projectName}</strong><br />{row.projectId}</td>{history ? <><td>{row.role}</td><td>{row.assignStartDate} ~ {row.assignEndDate}</td><td>{evaluationCell(row)}</td></> : <><td>{EVALUATION_TYPES[row.evaluationType]}</td><td>{row.evaluateeEmployeeName}</td><td className="wrap-cell">{row.workScore} / 5<p>{row.workComment}</p></td><td className="wrap-cell">{row.commScore} / 5<p>{row.commComment}</p></td><td>{row.evaluationDate}</td></>}</tr>)}
      {resource.data?.length === 0 && <tr><td colSpan={history ? 4 : 6} className="empty-cell">{history ? '참여 이력이 없습니다.' : '등록된 평가가 없습니다.'}</td></tr>}
    </tbody></table></div></div></RemoteState>
  </section>
}
export default function MyWorkspacePage({ mode, user, onUserChange }) {
  return mode === 'profile' ? <Profile user={user} onUserChange={onUserChange} /> : <Records mode={mode} />
}
