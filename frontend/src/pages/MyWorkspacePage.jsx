import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import { api } from '../services/api'
import { sessionUser } from '../services/auth'
import { EDUCATIONS, EVALUATION_TYPES, passwordError } from '../services/domain'

function Profile({ user, onUserChange }) {
  const profile = useResource('/me')
  const careers = useResource('/me/careers')
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [busy, setBusy] = useState(false)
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
  const p = profile.data
  return <section className="content-page narrow-page"><h1>내 정보</h1>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={profile}>{p && <>
      <section className="panel"><dl className="detail-list">{[['직원번호', p.employeeId], ['이메일', p.loginId], ['주민등록번호', p.rrn], ['입사일', p.hireDate], ['직군', p.jobGroup], ['권한', p.authLevel], ['기술등급', p.techGrade], ['총 경력', p.totalCareer], ['재직 상태', p.employmentStatus], ['보유 기술', p.skills.map((s) => s.skillName).join(', ')]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || '—'}</dd></div>)}</dl></section>
      <form className="panel form-panel" onSubmit={save} key={`${p.employeeName}:${p.finalEducation}`}><h2>기본 정보 수정</h2><fieldset disabled={busy}><label className="field">이름<input name="employeeName" defaultValue={p.employeeName || user.name} maxLength={50} required /></label><label className="field">최종 학력<select name="finalEducation" defaultValue={p.finalEducation}>{EDUCATIONS.map((e) => <option key={e}>{e}</option>)}</select></label><button className="button primary">저장</button></fieldset></form>
    </>}</RemoteState>
    <form className="panel form-panel" onSubmit={(event) => save(event, true)}><h2>비밀번호 변경</h2><fieldset disabled={busy}><label className="field">현재 비밀번호<input name="currentPassword" type="password" autoComplete="current-password" required /></label><label className="field">새 비밀번호<input name="newPassword" type="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label><p className="help-text">영문·숫자·특수문자 포함 8~64자, 공백 제외</p><label className="field">새 비밀번호 확인<input name="confirmation" type="password" autoComplete="new-password" required /></label><button className="button primary">비밀번호 변경</button></fieldset></form>
    <RemoteState resource={careers}>{careers.data && <section className="panel form-panel"><h2>입사 전 경력 · {careers.data.priorCareer}</h2>{careers.data.careers.map((career) => <article key={career.careerId}><h3>{career.companyName}</h3><p>{career.startDate} ~ {career.endDate} · {career.roleDescription}</p><p>{career.workDescription}</p></article>)}{careers.data.careers.length === 0 && <p>등록된 경력이 없습니다.</p>}</section>}</RemoteState>
  </section>
}
function Records({ mode }) {
  const history = mode === 'history'
  const resource = useResource(history ? '/history/me' : '/evaluations/me')
  return <section className="content-page"><h1>{history ? '내 참여 이력' : '내가 작성·입력한 평가'}</h1>
    <RemoteState resource={resource}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>프로젝트</th>{history ? <><th>직무</th><th>투입 기간</th></> : <><th>유형 / 대상</th><th>업무 평가</th><th>소통 평가</th><th>평가일</th></>}</tr></thead><tbody>
      {resource.data?.map((row) => <tr key={history ? row.assignmentId : row.evaluationId}><td>{row.projectName}<br />{row.projectId}</td>{history ? <><td>{row.role}</td><td>{row.assignStartDate} ~ {row.assignEndDate}</td></> : <><td>{EVALUATION_TYPES[row.evaluationType]}<br />{row.evaluateeEmployeeName}</td><td className="wrap-cell">{row.workScore} / 5<p>{row.workComment}</p></td><td className="wrap-cell">{row.commScore} / 5<p>{row.commComment}</p></td><td>{row.evaluationDate}</td></>}</tr>)}
      {resource.data?.length === 0 && <tr><td colSpan={history ? 3 : 5} className="empty-cell">등록된 {history ? '참여 이력' : '평가'}이 없습니다.</td></tr>}
    </tbody></table></div></div></RemoteState>
  </section>
}
export default function MyWorkspacePage({ mode, user, onUserChange }) {
  return mode === 'profile' ? <Profile user={user} onUserChange={onUserChange} /> : <Records mode={mode} />
}
