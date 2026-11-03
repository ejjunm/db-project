import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import { api, query } from '../services/api'

function EmployeeEditor({ employeeId, user }) {
  const employee = useResource(`/employees/${employeeId}`)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [temporary, setTemporary] = useState('')
  async function change(suffix, body, message) {
    if (busy) return
    setError(''); setNotice(''); setTemporary(''); setBusy(true)
    try {
      const result = await api(`/employees/${employeeId}/${suffix}`, { method: suffix === 'password-reset' ? 'POST' : 'PATCH', ...(body ? { body } : {}) })
      if (result?.tempPassword) setTemporary(result.tempPassword)
      setNotice(message); employee.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const e = employee.data
  const self = employeeId === user.employeeId
  return <section className="panel form-panel">
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    {temporary && <div className="form-message" role="status">임시 비밀번호: <strong>{temporary}</strong><p>직원에게 전달 후 닫아 주세요. 다시 조회할 수 없습니다.</p><button className="button ghost compact" onClick={() => setTemporary('')}>닫기</button></div>}
    <RemoteState resource={employee}>{e && <><h2>{e.employeeName} · {e.employeeId}</h2><p>{e.loginId} · {e.jobGroup} · {e.employmentStatus}</p><p>입사일: {e.hireDate} · 기술등급: {e.techGrade || '미정'} · 총 경력: {e.totalCareer || '—'}</p>
      <form key={e.authLevel} onSubmit={(event) => { event.preventDefault(); const authLevel = new FormData(event.currentTarget).get('authLevel'); if (window.confirm('이 직원의 권한을 변경하시겠습니까?')) change('auth-level', { authLevel }, '권한을 변경했습니다.') }}>
        <fieldset disabled={busy || self}><label className="field">권한<select name="authLevel" defaultValue={e.authLevel}><option>일반직원</option><option>경영진</option></select></label><button className="button primary">권한 저장</button></fieldset>
      </form>{self && <p className="help-text">본인의 권한·재직 상태는 변경할 수 없습니다.</p>}
      <div className="form-actions"><button className="button ghost" disabled={busy} onClick={() => { if (window.confirm('이 직원의 비밀번호를 초기화하시겠습니까?')) change('password-reset', null, '임시 비밀번호를 발급했습니다.') }}>비밀번호 초기화</button><button className="button danger" disabled={busy || self} onClick={() => { const employmentStatus = e.employmentStatus === '재직' ? '퇴직' : '재직'; if (window.confirm(`${employmentStatus} 상태로 변경하시겠습니까? 기존 이력은 유지됩니다.`)) change('status', { employmentStatus }, '재직 상태를 변경했습니다.') }}>{e.employmentStatus === '재직' ? '퇴직 처리' : '재직으로 복원'}</button></div>
    </>}</RemoteState>
  </section>
}
export default function PermissionManagementPage({ user }) {
  const [keyword, setKeyword] = useState('')
  const employees = useResource(`/employees${query({ employeeName: keyword })}`)
  const [selected, setSelected] = useState('')
  return <section className="content-page"><h1>직원 및 권한 관리</h1><form className="panel filter-panel" onSubmit={(event) => { event.preventDefault(); setKeyword(new FormData(event.currentTarget).get('employeeName').trim()); setSelected('') }}><label>직원 이름<input name="employeeName" /></label><button className="button primary">검색</button></form>
    <RemoteState resource={employees}><div className="permission-layout"><section className="panel account-list">{employees.data?.map((e) => <button key={e.employeeId} className={selected === e.employeeId ? 'selected' : ''} onClick={() => setSelected(e.employeeId)}><span className="employee-avatar">{e.employeeName.charAt(0)}</span><span><strong>{e.employeeName}</strong><small>{e.employeeId}</small></span></button>)}{employees.data?.length === 0 && <p className="empty-state">직원이 없습니다.</p>}</section>{selected ? <EmployeeEditor key={selected} employeeId={selected} user={user} /> : <p>관리할 직원을 선택해 주세요.</p>}</div></RemoteState>
  </section>
}
