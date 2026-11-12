import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import { api, query } from '../services/api'
import { JOB_GROUPS } from '../services/domain'
import { hrChanges, TECH_GRADES } from '../services/employeeForms'

function EmployeeEditor({ employeeId, user, onChanged }) {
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
      setNotice(message); employee.reload(); onChanged()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  function saveHr(event) {
    event.preventDefault()
    if (busy || !employee.data) return
    const body = hrChanges(Object.fromEntries(new FormData(event.currentTarget)), employee.data)
    if (!Object.keys(body).length) { setNotice('변경한 인사정보가 없습니다.'); setError(''); return }
    if (body.hireDate && employee.data.careers.some((career) => career.endDate >= body.hireDate)) {
      setError('입사일은 모든 입사 전 경력의 종료일보다 뒤여야 합니다.'); setNotice(''); return
    }
    if (window.confirm('이 직원의 인사정보를 저장하시겠습니까?')) change('hr', body, '인사정보를 저장했습니다.')
  }
  const e = employee.data
  const self = employeeId === user.employeeId
  return <section className="panel form-panel">
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    {temporary && <div className="form-message" role="status">임시 비밀번호: <strong>{temporary}</strong><p>직원에게 전달 후 닫아 주세요. 다시 조회할 수 없습니다.</p><button className="button ghost compact" onClick={() => setTemporary('')}>닫기</button></div>}
    <RemoteState resource={employee}>{e && <><h2>{e.employeeName} · {e.employeeId}</h2>
      <dl className="detail-list">{[['이메일', e.loginId], ['주민등록번호', e.rrn], ['최종 학력', e.finalEducation], ['입사일', e.hireDate], ['직군', e.jobGroup], ['기술등급', e.techGrade], ['권한', e.authLevel], ['재직 상태', e.employmentStatus], ['총 경력', e.totalCareer]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || '—'}</dd></div>)}</dl>
      <section><h3>보유 기술</h3>{e.skills.length ? <ul className="skill-list">{e.skills.map((skill) => <li key={skill.skillId}>{skill.skillName} · {skill.category}</li>)}</ul> : <p>등록된 기술이 없습니다.</p>}</section>
      <section><h3>입사 전 경력</h3>{e.careers.map((career) => <article className="record-card" key={career.careerId}><h4>{career.companyName}</h4><p>{career.startDate} ~ {career.endDate} · {career.roleDescription || '직무 미입력'}</p><p className="wrap-cell">{career.workDescription}</p></article>)}{!e.careers.length && <p>등록된 경력이 없습니다.</p>}</section>
      <form key={`${e.hireDate}:${e.techGrade}:${e.jobGroup}`} onSubmit={saveHr}><h3>인사정보 수정</h3>
        <fieldset disabled={busy}>
          <label className="field">기술등급<select name="techGrade" defaultValue={e.techGrade || ''}><option value="" disabled>등급 미정</option>{TECH_GRADES.map((grade) => <option key={grade}>{grade}</option>)}</select></label>
          <label className="field">입사일<input name="hireDate" type="date" defaultValue={e.hireDate} required /></label>
          <label className="field">직군<select name="jobGroup" defaultValue={e.jobGroup} required>{JOB_GROUPS.map((group) => <option key={group}>{group}</option>)}</select></label>
          <label className="field">새 주민등록번호<input name="rrn" autoComplete="off" inputMode="numeric" pattern="[0-9]{6}-?[0-9]{7}" maxLength={14} placeholder="변경할 때만 입력" /></label>
          <p className="help-text">주민등록번호를 비워 두면 기존 값을 유지합니다. 입사일·직군 변경은 기존 경력 및 투입 이력에 따라 제한될 수 있습니다.</p>
          <button className="button primary">인사정보 저장</button>
        </fieldset>
      </form>
      <h3>권한 및 계정 관리</h3>
      <form key={e.authLevel} onSubmit={(event) => { event.preventDefault(); const authLevel = new FormData(event.currentTarget).get('authLevel'); if (window.confirm('이 직원의 권한을 변경하시겠습니까?')) change('auth-level', { authLevel }, '권한을 변경했습니다.') }}>
        <fieldset disabled={busy || self}><label className="field">권한<select name="authLevel" defaultValue={e.authLevel}><option>일반직원</option><option>경영진</option></select></label><button className="button primary">권한 저장</button></fieldset>
      </form>{self && <p className="help-text">본인의 권한·재직 상태는 변경할 수 없습니다.</p>}
      <div className="form-actions"><button className="button ghost" disabled={busy} onClick={() => { if (window.confirm('이 직원의 비밀번호를 초기화하시겠습니까?')) change('password-reset', null, '임시 비밀번호를 발급했습니다.') }}>비밀번호 초기화</button><button className="button danger" disabled={busy || self} onClick={() => { const employmentStatus = e.employmentStatus === '재직' ? '퇴직' : '재직'; if (window.confirm(`${employmentStatus} 상태로 변경하시겠습니까? 기존 이력은 유지됩니다.`)) change('status', { employmentStatus }, '재직 상태를 변경했습니다.') }}>{e.employmentStatus === '재직' ? '퇴직 처리' : '재직으로 복원'}</button></div>
    </>}</RemoteState>
  </section>
}
export default function PermissionManagementPage({ user }) {
  const [filters, setFilters] = useState({})
  const employees = useResource(`/employees${query(filters)}`)
  const skills = useResource('/skills')
  const [selected, setSelected] = useState('')
  function search(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    setFilters({ ...values, employeeName: values.employeeName.trim() }); setSelected('')
  }
  return <section className="content-page"><h1>직원 및 권한 관리</h1>
    <form className="panel filter-panel" key={JSON.stringify(filters)} onSubmit={search}>
      <label>직원 이름<input name="employeeName" defaultValue={filters.employeeName || ''} /></label>
      <label>직군<select name="jobGroup" defaultValue={filters.jobGroup || ''}><option value="">전체</option>{JOB_GROUPS.map((group) => <option key={group}>{group}</option>)}</select></label>
      <label>기술등급<select name="techGrade" defaultValue={filters.techGrade || ''}><option value="">전체</option>{TECH_GRADES.map((grade) => <option key={grade}>{grade}</option>)}</select></label>
      <label>재직 상태<select name="status" defaultValue={filters.status || ''}><option value="">전체</option><option>재직</option><option>퇴직</option></select></label>
      <RemoteState resource={skills}><label>보유 기술<select name="skillId" defaultValue={filters.skillId || ''}><option value="">전체</option>{skills.data?.map((skill) => <option key={skill.skillId} value={skill.skillId}>{skill.skillName}</option>)}</select></label></RemoteState>
      <div className="form-actions"><button className="button primary">검색</button><button type="button" className="button ghost" onClick={(event) => { event.currentTarget.form.reset(); setFilters({}); setSelected('') }}>초기화</button></div>
    </form>
    <div className="permission-layout"><RemoteState resource={employees}><section className="panel account-list"><h2>직원 · {employees.data?.length || 0}명</h2>{employees.data?.map((e) => <button key={e.employeeId} className={selected === e.employeeId ? 'selected' : ''} onClick={() => setSelected(e.employeeId)}><span className="employee-avatar">{e.employeeName.charAt(0)}</span><span><strong>{e.employeeName}</strong><small>{e.employeeId} · {e.employmentStatus}</small><small>{e.jobGroup} · {e.techGrade || '등급 미정'}</small></span></button>)}{employees.data?.length === 0 && <p className="empty-state">조건에 맞는 직원이 없습니다.</p>}</section></RemoteState>
      {selected ? <EmployeeEditor key={selected} employeeId={selected} user={user} onChanged={employees.reload} /> : <p>관리할 직원을 선택해 주세요.</p>}
    </div>
  </section>
}
