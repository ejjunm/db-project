import { useState } from 'react'
import { Link } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { api, query } from '../services/api'
import { JOB_GROUPS, todaySeoul } from '../services/domain'
import { AUTH_LEVELS, authLabel } from '../services/auth'
import { hrChanges, managementLimits, TECH_GRADES } from '../services/employeeForms'
import { hasPermission, PERMISSIONS } from '../services/permissions'

const AUTH_HELP = {
  일반직원: '내 정보·경력, 참여 이력, 평가 작성만 사용합니다.',
  인사관리: '직원 등록·직원번호 발급, 인사정보·일반 직원 계정(비밀번호 초기화·퇴직), 기술 관리와 평가 결과·인센티브 자료를 다룹니다. 경영관리 직군만 받을 수 있습니다.',
  경영진: '모든 기능을 사용합니다. 권한 부여·회수와 프로젝트·투입·고객사 관리는 경영진만 할 수 있습니다.',
}

function EmployeeEditor({ employeeId, user, permissions, onChanged }) {
  const employee = useResource(`/employees/${employeeId}`)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [temporary, setTemporary] = useState('')
  const [invite, setInvite] = useState(null)
  // RRN is only corrected when it was mistyped at signup (SFR-002-04), so its input stays hidden until asked for.
  const [fixRrn, setFixRrn] = useState(false)
  async function change(suffix, body, message) {
    if (busy) return
    setError(''); setNotice(''); setTemporary(''); setInvite(null); setBusy(true)
    try {
      const result = await api(`/employees/${employeeId}/${suffix}`, { method: ['password-reset', 'invite'].includes(suffix) ? 'POST' : 'PATCH', ...(body ? { body } : {}) })
      if (result?.tempPassword) setTemporary(result.tempPassword)
      if (result?.inviteCode) setInvite(result)
      setNotice(message); setFixRrn(false); employee.reload(); onChanged()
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
    if (window.confirm(body.rrn ? '주민등록번호를 정정하고 인사정보를 저장하시겠습니까?' : '이 직원의 인사정보를 저장하시겠습니까?')) change('hr', body, '인사정보를 저장했습니다.')
  }
  const e = employee.data
  const limits = e ? managementLimits(user, e) : null
  const self = limits?.self
  const [authLevel, setAuthLevel] = useState(null)
  return <section className="panel editor-panel">
    <RemoteState resource={employee}>{e && <>
      <header className="editor-head">
        <span className="profile-avatar" aria-hidden="true">{e.employeeName.charAt(0)}</span>
        <div><h2>{e.employeeName} <span className={`state-tag ${e.employmentStatus === '재직' ? '' : 'off'}`}>{e.employmentStatus}</span>{!limits.hasAccount && <span className="state-tag waiting">미가입</span>}</h2><p>{e.employeeId} · {e.loginId || '아직 회원가입하지 않았습니다'}</p></div>
        <div className="header-actions">
          {hasPermission(permissions, PERMISSIONS.HISTORY_MANAGE) && <Link className="button ghost compact" to={`/admin/history?employeeId=${e.employeeId}`}>투입 이력</Link>}
          {limits.hasAccount ? <button className="button ghost compact" disabled={busy || !limits.resetPassword} onClick={() => { if (window.confirm('이 직원의 비밀번호를 초기화하시겠습니까?')) change('password-reset', null, '임시 비밀번호를 발급했습니다.') }}>비밀번호 초기화</button>
            : <button className="button ghost compact" disabled={busy || !limits.reissueInvite} onClick={() => { if (window.confirm('초대 코드를 새로 발급하시겠습니까? 이전 코드는 바로 쓸 수 없게 됩니다.')) change('invite', null, '초대 코드를 새로 발급했습니다.') }}>초대 코드 재발급</button>}
          <button className="button danger compact" disabled={busy || !limits.changeStatus} onClick={() => { const employmentStatus = e.employmentStatus === '재직' ? '퇴직' : '재직'; if (window.confirm(`${employmentStatus} 상태로 변경하시겠습니까? 기존 이력은 유지됩니다.`)) change('status', { employmentStatus }, '재직 상태를 변경했습니다.') }}>{e.employmentStatus === '재직' ? '퇴직 처리' : '재직으로 복원'}</button>
        </div>
      </header>
      <div className="editor-body">
        {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
        {temporary && <div className="form-message" role="status">임시 비밀번호: <strong>{temporary}</strong><p>직원에게 전달 후 닫아 주세요. 다시 조회할 수 없습니다.</p><button className="button ghost compact" onClick={() => setTemporary('')}>닫기</button></div>}
        {invite && <div className="form-message" role="status">초대 코드: <strong className="mono">{invite.inviteCode}</strong> ({invite.inviteExpiresAt}까지)<p>직원의 개인 연락처로 직원번호와 함께 전달해 주세요. 다시 조회할 수 없습니다.</p><button className="button ghost compact" onClick={() => setInvite(null)}>닫기</button></div>}
        {self && <p className="help-text">본인의 인사정보·권한·재직 상태는 직접 바꿀 수 없습니다. 다른 담당자에게 요청해 주세요.</p>}
        {limits.lockedAccount && <p className="form-message" role="status">{authLabel(e.authLevel)} 계정의 비밀번호·재직 상태는 경영진만 바꿀 수 있습니다 (관리자 계정 보호). 인사정보(기술등급·입사일 등)는 수정할 수 있습니다.</p>}
        {!limits.hasAccount && <p className="form-message" role="status">직원번호 <strong>{e.employeeId}</strong>로 아직 회원가입하지 않았습니다. {e.inviteExpiresAt ? (e.inviteExpiresAt < todaySeoul() ? `초대 코드가 ${e.inviteExpiresAt}에 만료됐습니다. 재발급해 전달해 주세요.` : `초대 코드는 ${e.inviteExpiresAt}까지 쓸 수 있습니다.`) : '초대 코드를 발급해 전달해 주세요.'}</p>}
        <dl className="detail-list boxed">{[['주민등록번호', e.rrn], ['최종 학력', e.finalEducation], ['입사일', e.hireDate], ['직군', e.jobGroup], ['기술등급', e.techGrade], ['권한', authLabel(e.authLevel)], ['총 경력', e.totalCareer]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || '—'}</dd></div>)}</dl>
        <section className="editor-section"><h3>보유 기술</h3>{e.skills.length ? <ul className="skill-list">{e.skills.map((skill) => <li key={skill.skillId}>{skill.skillName} · {skill.category}{skill.status === '검토중' && <em className="pending-tag">검토중</em>}</li>)}</ul> : <p className="help-text">등록된 기술이 없습니다.</p>}</section>
        <section className="editor-section"><h3>입사 전 경력</h3>{e.careers.map((career) => <article className="record-card" key={career.careerId}><h4>{career.companyName}</h4><p>{career.startDate} ~ {career.endDate} · {career.roleDescription || '직무 미입력'}</p><p className="wrap-cell">{career.workDescription}</p></article>)}{!e.careers.length && <p className="help-text">등록된 경력이 없습니다.</p>}</section>
        <div className="editor-forms">
          <form className="editor-section" key={`${e.hireDate}:${e.techGrade}:${e.jobGroup}:${e.rrn}`} onSubmit={saveHr}><h3>인사정보 수정</h3>
            <fieldset disabled={busy || !limits.editHr}>
              <div className="form-grid">
                <label className="field">기술등급<select name="techGrade" defaultValue={e.techGrade || ''}><option value="" disabled>등급 미정</option>{TECH_GRADES.map((grade) => <option key={grade}>{grade}</option>)}</select></label>
                <label className="field">직군<select name="jobGroup" defaultValue={e.jobGroup} required>{JOB_GROUPS.map((group) => <option key={group}>{group}</option>)}</select></label>
                <label className="field">입사일<input name="hireDate" type="date" defaultValue={e.hireDate} required /></label>
              </div>
              <label className="check-field"><input type="checkbox" checked={fixRrn} onChange={(event) => setFixRrn(event.target.checked)} />주민등록번호 정정 <span>가입 때 잘못 입력한 경우에만</span></label>
              {fixRrn && <label className="field">정정할 주민등록번호 (현재 {e.rrn})<input name="rrn" autoComplete="off" inputMode="numeric" pattern="[0-9]{6}-?[0-9]{7}" maxLength={14} placeholder="000000-0000000" required autoFocus /></label>}
              <p className="help-text">입사일·직군 변경은 기존 경력 및 투입 이력에 따라 제한될 수 있습니다.</p>
              <div className="form-actions"><button className="button primary">인사정보 저장</button></div>
            </fieldset>
          </form>
          <form className="editor-section" key={e.authLevel} onSubmit={(event) => { event.preventDefault(); const next = new FormData(event.currentTarget).get('authLevel'); if (window.confirm(`이 직원의 권한을 ${authLabel(next)}(으)로 변경하시겠습니까?`)) change('auth-level', { authLevel: next }, '권한을 변경했습니다.') }}><h3>권한</h3>
            <fieldset disabled={busy || !limits.changeAuth}>
              <label className="field">권한<select name="authLevel" defaultValue={e.authLevel} onChange={(event) => setAuthLevel(event.target.value)}>{limits.authOptions.map((level) => <option key={level} value={level}>{authLabel(level)}</option>)}{limits.hrRoleBlocked && <option value="인사관리" disabled>{authLabel('인사관리')} (경영관리 직군만)</option>}</select></label>
              <p className="help-text">{AUTH_HELP[authLevel || e.authLevel]}{limits.hrRoleBlocked && ' 인사·경영관리 권한은 인사 업무를 맡는 경영관리 직군에게만 줄 수 있습니다. 이 직원에게 인사 업무를 맡기려면 먼저 왼쪽 인사정보에서 직군을 경영관리로 바꿔 주세요.'}</p>
              {user.authLevel === AUTH_LEVELS.MANAGER ? <div className="form-actions"><button className="button primary">권한 저장</button></div>
                : <p className="form-message" role="status">권한 부여·회수는 경영진만 할 수 있습니다. 필요하면 경영진에게 요청해 주세요.</p>}
            </fieldset>
          </form>
        </div>
      </div>
    </>}</RemoteState>
  </section>
}
export default function PermissionManagementPage({ user, permissions }) {
  const [filters, setFilters] = useState({})
  const employees = useResource(`/employees${query(filters)}`)
  const everyone = useResource('/employees')
  const skills = useResource('/skills')
  const [selected, setSelected] = useState('')
  function search(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const next = values
    setFilters(next); setSelected('')
    if (query(next) === query(filters)) employees.reload()
  }
  return <section className="content-page">
    <PageHeader eyebrow="EMPLOYEES" title="직원 검색·권한" description="직원을 검색해 인사정보·경력·보유 기술을 확인하고, 권한과 재직 상태를 관리합니다."
      actions={hasPermission(permissions, PERMISSIONS.EMPLOYEE_REGISTER) && <Link className="button primary" to="/admin/employees/new">직원 등록</Link>} />
    <form className="panel filter-panel" key={JSON.stringify(filters)} onSubmit={search}>
      <label>직원 이름{everyone.data ? <SearchSelect items={everyone.data} value={selected} onChange={setSelected}
        getKey={(e) => e.employeeId} getLabel={(e) => e.employeeName} getDetail={(e) => `${e.jobGroup} · ${e.techGrade || '등급 미정'} · ${e.employmentStatus}`} />
        : <input disabled placeholder="직원 목록 불러오는 중…" />}</label>
      <label>직군<select name="jobGroup" defaultValue={filters.jobGroup || ''}><option value="">전체</option>{JOB_GROUPS.map((group) => <option key={group}>{group}</option>)}</select></label>
      <label>기술등급<select name="techGrade" defaultValue={filters.techGrade || ''}><option value="">전체</option>{TECH_GRADES.map((grade) => <option key={grade}>{grade}</option>)}</select></label>
      <label>재직 상태<select name="status" defaultValue={filters.status || ''}><option value="">전체</option><option>재직</option><option>퇴직</option></select></label>
      <label>권한<select name="authLevel" defaultValue={filters.authLevel || ''}><option value="">전체</option>{Object.values(AUTH_LEVELS).map((level) => <option key={level} value={level}>{authLabel(level)}</option>)}</select></label>
      <label>가입 여부<select name="hasAccount" defaultValue={filters.hasAccount || ''}><option value="">전체</option><option value="true">가입</option><option value="false">미가입</option></select></label>
      <RemoteState resource={skills}><label>보유 기술<select name="skillId" defaultValue={filters.skillId || ''}><option value="">전체</option>{skills.data?.map((skill) => <option key={skill.skillId} value={skill.skillId}>{skill.skillName}</option>)}</select></label></RemoteState>
      <div className="table-actions"><button className="button primary">검색</button><button type="button" className="button ghost" onClick={(event) => { event.currentTarget.form.reset(); setFilters({}); setSelected(''); if (!query(filters)) employees.reload() }}>초기화</button></div>
    </form>
    <div className="permission-layout"><RemoteState resource={employees}><section className="panel list-panel">
      <div className="list-panel-head"><h2>직원</h2><span>{employees.data?.length || 0}명</span></div>
      <div className="account-list scroll">{employees.data?.map((e) => <button key={e.employeeId} className={selected === e.employeeId ? 'selected' : ''} onClick={() => setSelected(e.employeeId)}><span className="employee-avatar">{e.employeeName.charAt(0)}</span><span><strong>{e.employeeName}</strong><small>{[e.employeeId, e.jobGroup, e.techGrade || (e.jobGroup === '개발' ? '등급 미정' : '')].filter(Boolean).join(' · ')}</small></span>{e.employmentStatus !== '재직' ? <span className="state-tag off">{e.employmentStatus}</span> : !e.hasAccount ? <span className="state-tag waiting">미가입</span> : e.authLevel !== '일반직원' ? <span className={`state-tag role ${e.authLevel === '경영진' ? 'manager' : 'hr'}`}>{authLabel(e.authLevel)}</span> : null}</button>)}{employees.data?.length === 0 && <p className="empty-state">조건에 맞는 직원이 없습니다.</p>}</div>
    </section></RemoteState>
      {selected ? <EmployeeEditor key={selected} employeeId={selected} user={user} permissions={permissions} onChanged={() => { employees.reload(); everyone.reload() }} /> : <div className="panel empty-state select-hint"><strong>직원을 선택해 주세요</strong><p>왼쪽 목록에서 직원을 선택하면 인사정보, 경력, 보유 기술과 관리 메뉴가 표시됩니다.</p></div>}
    </div>
  </section>
}
