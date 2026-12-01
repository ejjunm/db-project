import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import { api, query } from '../services/api'
import { EDUCATIONS, JOB_GROUPS, todaySeoul } from '../services/domain'
import { registerError, TECH_GRADES } from '../services/employeeForms'

// HR registers a new (or not-yet-registered existing) employee; the system issues the employee number
// from the hire year and a one-time invite code. The person signs up with both, so their account links to this record
// without typing a resident registration number on the web.
export default function EmployeeRegisterPage() {
  const pending = useResource(`/employees${query({ hasAccount: false, status: '재직' })}`)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  // Employee number + invite code just issued (the code is shown only once; the server keeps a hash)
  const [issued, setIssued] = useState(null)
  const [formVersion, setFormVersion] = useState(0)
  const [jobGroup, setJobGroup] = useState('개발')
  const today = todaySeoul()

  async function submit(event) {
    event.preventDefault()
    if (busy) return
    const form = Object.fromEntries(new FormData(event.currentTarget))
    setError(''); setIssued(null)
    const invalid = registerError(form, today)
    if (invalid) { setError(invalid); return }
    if (!window.confirm(`${form.employeeName.trim()} (${form.hireDate} 입사, ${form.jobGroup})을 등록하고 직원번호를 발급하시겠습니까?`)) return
    setBusy(true)
    try {
      setIssued(await api('/employees', { method: 'POST', body: { ...form, employeeName: form.employeeName.trim(), rrn: form.rrn.trim(), techGrade: form.techGrade || null } }))
      setFormVersion((version) => version + 1); setJobGroup('개발'); pending.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function reissue(employee) {
    if (busy || !window.confirm(`${employee.employeeName}(${employee.employeeId})의 초대 코드를 새로 발급하시겠습니까? 이전 코드는 바로 쓸 수 없게 됩니다.`)) return
    setBusy(true); setError(''); setIssued(null)
    try {
      const result = await api(`/employees/${employee.employeeId}/invite`, { method: 'POST' })
      setIssued({ ...employee, ...result, reissued: true }); pending.reload()
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function cancel(employee) {
    if (busy || !window.confirm(`${employee.employeeName}(${employee.employeeId}) 등록을 취소하시겠습니까? 직원번호는 다시 쓰지 않습니다.`)) return
    setBusy(true); setError(''); setIssued(null)
    try { await api(`/employees/${employee.employeeId}`, { method: 'DELETE' }); pending.reload() }
    catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }

  return <section className="content-page">
    <PageHeader eyebrow="ONBOARDING" title="직원 등록" description="입사자(또는 아직 시스템에 없는 기존 직원)의 기본 신원 정보를 등록하면 직원번호와 1회용 초대 코드가 발급됩니다. 직원은 두 값으로 회원가입해 계정을 만듭니다." />
    <div className="split-2">
      <form className="panel form-panel" key={formVersion} onSubmit={submit}><h2>입사자 정보</h2>
        {error && <p className="form-message error" role="alert">{error}</p>}
        <fieldset disabled={busy}>
          <div className="form-grid">
            <label className="field">이름<input name="employeeName" required maxLength={50} autoFocus /></label>
            <label className="field">주민등록번호<input name="rrn" autoComplete="off" inputMode="numeric" pattern="[0-9]{6}-?[0-9]{7}" maxLength={14} placeholder="000000-0000000" required /></label>
            <label className="field">입사일 (예정일 포함)<input name="hireDate" type="date" required /></label>
            <label className="field">최종 학력<select name="finalEducation" defaultValue="학사">{EDUCATIONS.map((item) => <option key={item}>{item}</option>)}</select></label>
            <label className="field">직군<select name="jobGroup" value={jobGroup} onChange={(event) => setJobGroup(event.target.value)}>{JOB_GROUPS.map((item) => <option key={item}>{item}</option>)}</select></label>
            <label className="field"><span>기술등급 <span className="optional">선택</span></span><select name="techGrade" defaultValue=""><option value="">나중에 부여</option>{TECH_GRADES.map((grade) => <option key={grade}>{grade}</option>)}</select></label>
          </div>
          <ul className="rule-list">
            <li>직원번호는 <strong>입사연도 + 연도별 순번 4자리</strong>로 자동 발급됩니다. 지금 등록해도 2019년 입사자는 2019로 시작합니다.</li>
            <li>회원가입용 <strong>초대 코드</strong>가 함께 발급됩니다 (14일 유효, 1회용). 주민등록번호는 급여·4대보험 처리를 위해 인사만 보관하고, 직원에게 가입 때 다시 입력받지 않습니다.</li>
            <li>권한은 일반직원으로 시작합니다. 인사·경영진 권한은 <strong>경영진</strong>이 직원 검색·권한 화면에서 부여합니다.</li>
            <li>{jobGroup === '개발' ? '개발 직군은 프로젝트에 투입할 수 있습니다. 기술등급은 경력을 확인한 뒤 부여해도 됩니다.' : '개발 외 직군은 프로젝트에 투입되지 않습니다.'}</li>
          </ul>
          <div className="form-actions"><button className="button primary">{busy ? '등록 중…' : '등록하고 직원번호 발급'}</button></div>
        </fieldset>
      </form>
      <div className="stack">
        {issued && <section className="panel issued-card" role="status">
          <p className="eyebrow">{issued.reissued ? 'INVITE CODE REISSUED' : 'EMPLOYEE NUMBER ISSUED'}</p>
          <dl className="issued-values">
            <div><dt>직원번호</dt><dd className="issued-number">{issued.employeeId}</dd></div>
            <div><dt>초대 코드</dt><dd className="issued-number">{issued.inviteCode}</dd></div>
          </dl>
          <p>{issued.employeeName} · {issued.jobGroup} · {issued.hireDate} 입사 · 초대 코드 {issued.inviteExpiresAt}까지</p>
          <div className="form-note column"><p>직원의 <strong>개인 연락처(문자·개인 메일)</strong>로 직원번호와 초대 코드를 전달하고, 회원가입 화면에서 이름과 함께 입력하도록 안내해 주세요. 초대 코드는 지금만 볼 수 있습니다. 잃어버리면 아래 목록에서 재발급하세요.</p></div>
          <div className="form-actions"><button type="button" className="button ghost compact" onClick={() => navigator.clipboard?.writeText(`직원번호 ${issued.employeeId} / 초대 코드 ${issued.inviteCode} (${issued.inviteExpiresAt}까지)`)}>안내 문구 복사</button></div>
        </section>}
        <RemoteState resource={pending}><section className="panel side-panel">
          <h2>가입 대기 <small>{pending.data?.length ?? 0}명</small></h2>
          <p className="help-text">직원번호는 발급됐지만 아직 회원가입하지 않은 직원입니다. 초대 코드를 잃어버렸거나 만료됐다면 재발급하고, 잘못 등록했다면 가입 전에만 취소할 수 있습니다.</p>
          {pending.data?.length ? <ul className="side-list">{pending.data.map((employee) => <li key={employee.employeeId}>
            <div><strong>{employee.employeeName} <span className="mono">{employee.employeeId}</span></strong><span>{employee.jobGroup} · {employee.hireDate > today ? `${employee.hireDate} 입사 예정` : `${employee.hireDate} 입사`}</span>
              <span className={!employee.inviteExpiresAt || employee.inviteExpiresAt < today ? 'invite-state expired' : 'invite-state'}>{!employee.inviteExpiresAt ? '초대 코드 없음' : employee.inviteExpiresAt < today ? `초대 코드 만료 (${employee.inviteExpiresAt})` : `초대 코드 ${employee.inviteExpiresAt}까지`}</span></div>
            <div className="row-actions"><button type="button" className="button ghost compact" disabled={busy} onClick={() => reissue(employee)}>재발급</button><button type="button" className="delete-button" disabled={busy} onClick={() => cancel(employee)}>등록 취소</button></div>
          </li>)}</ul> : <p className="empty-line">가입을 기다리는 직원이 없습니다.</p>}
        </section></RemoteState>
      </div>
    </div>
  </section>
}
