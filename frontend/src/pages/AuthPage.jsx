import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { BrandMark } from '../layouts/MainLayout'
import { login, register } from '../services/auth'
import { api, query } from '../services/api'
import { EDUCATIONS, JOB_GROUPS, passwordError } from '../services/domain'

const TITLES = {
  login: ['SIGN IN', '로그인', '사내 계정(이메일)으로 로그인해 주세요.'],
  register: ['SIGN UP', '회원가입', '계정 정보와 인사 정보를 입력하면 바로 로그인할 수 있습니다.'],
  'forgot-password': ['PASSWORD', '비밀번호 초기화 안내', '비밀번호는 경영진 담당자가 초기화합니다.'],
}

function AuthHero() {
  return <aside className="auth-hero">
    <BrandMark to="/login" inverse />
    <div className="auth-hero-copy">
      <p className="eyebrow line">PROJECT × PEOPLE</p>
      <h1>프로젝트와 사람을,<br /><span className="gradient-text">하나로 연결합니다</span></h1>
      <p>㈜프람트솔루션의 프로젝트 수행 현황과 인력 투입, <strong>경력·기술과 평가</strong>를 한곳에서 관리합니다.</p>
    </div>
    <ul className="auth-hero-points"><li>프로젝트·투입 관리</li><li>경력·기술 관리</li><li>프로젝트 종료 평가</li></ul>
  </aside>
}

export default function AuthPage({ mode, onLogin }) {
  const navigate = useNavigate()
  const location = useLocation()
  const [email, setEmail] = useState(location.state?.email || '')
  const [error, setError] = useState('')
  const [notice, setNotice] = useState(location.state?.registered ? '가입이 완료되었습니다. 로그인해 주세요.' : '')
  const [idStatus, setIdStatus] = useState(null)
  const [busy, setBusy] = useState(false)
  const [checking, setChecking] = useState(false)
  const signup = mode === 'register'
  const forgot = mode === 'forgot-password'
  const [eyebrow, title, subtitle] = TITLES[mode]
  async function checkEmail() {
    setError(''); setNotice('')
    if (!/^\S+@\S+\.\S+$/.test(email.trim())) { setIdStatus({ ok: false, text: '이메일 형식으로 입력해 주세요.' }); return }
    setChecking(true)
    try {
      const result = await api(`/auth/login-id/check${query({ loginId: email.trim().toLowerCase() })}`, { anonymous: true })
      setIdStatus(result.available ? { ok: true, text: '사용 가능한 이메일입니다. 최종 중복 확인은 가입할 때 진행됩니다.' } : { ok: false, text: '이미 사용 중인 이메일입니다. 다른 이메일을 입력해 주세요.' })
    } catch (failure) { setError(failure.message) } finally { setChecking(false) }
  }
  async function submit(event) {
    event.preventDefault()
    if (busy) return
    setError(''); setNotice('')
    const form = Object.fromEntries(new FormData(event.currentTarget))
    const loginId = email.trim().toLowerCase()
    if (signup) {
      const invalid = passwordError(form.password)
      if (invalid) { setError(invalid); return }
      if (form.password !== form.confirmation) { setError('비밀번호가 일치하지 않습니다.'); return }
      if (!form.employeeName.trim()) { setError('이름을 입력해 주세요.'); return }
      if (!/^\d{8}$/.test(form.employeeId) || form.employeeId.endsWith('0000') || !form.employeeId.startsWith(form.hireDate.slice(0, 4))) {
        setError('직원번호는 입사연도 4자리와 순번 4자리입니다. 발급받은 번호를 확인해 주세요.'); return
      }
    }
    setBusy(true)
    try {
      if (signup) {
        await register({ loginId, password: form.password, employeeId: form.employeeId, employeeName: form.employeeName.trim(), rrn: form.rrn, finalEducation: form.finalEducation, hireDate: form.hireDate, jobGroup: form.jobGroup })
        navigate('/login', { replace: true, state: { registered: true, email: loginId } })
      } else {
        onLogin(await login(loginId, form.password))
        navigate('/', { replace: true })
      }
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const emailField = <label className="field">이메일 (로그인 ID)
    <span className={signup ? 'input-with-action' : undefined}>
      <input name="loginId" type="email" autoComplete="username" placeholder="name@prampt.co.kr" value={email} onChange={(event) => { setEmail(event.target.value); setNotice(''); setIdStatus(null) }} required />
      {signup && <button type="button" className="button ghost" onClick={checkEmail}>{checking ? '확인 중…' : '중복 확인'}</button>}
    </span>
    {idStatus && <small className={`field-status ${idStatus.ok ? 'ok' : 'taken'}`} role="status">{idStatus.text}</small>}
  </label>
  return <div className={`auth-layout ${signup ? 'wide' : ''}`}>
    <AuthHero />
    <main className="auth-main">
      <div className="auth-form-wrap">
        <p className="eyebrow">{eyebrow}</p><h2>{title}</h2><p className="auth-subtitle">{subtitle}</p>
        {error && <p className="form-message error" role="alert">{error}</p>}
        {notice && <p className="form-message success" role="status">{notice}</p>}
        {forgot ? <div className="form-note column"><p>비밀번호를 잊으셨다면 경영진 담당자에게 초기화를 요청해 주세요.</p><p>발급받은 임시 비밀번호로 로그인한 뒤 <strong>내 정보·경력</strong>에서 새 비밀번호로 변경할 수 있습니다.</p></div> : <form onSubmit={submit}>
          <fieldset disabled={busy || checking}>
            {signup ? <>
              <h3 className="form-step"><span>1</span>계정 정보</h3>
              {emailField}
              <div className="form-grid">
                <label className="field">비밀번호<input type="password" name="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label>
                <label className="field">비밀번호 확인<input name="confirmation" type="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label>
              </div>
              <p className="help-text field-hint">영문·숫자·특수문자 포함 8~64자, 공백 제외</p>
              <h3 className="form-step"><span>2</span>인사 정보</h3>
              <div className="form-grid">
                <label className="field">이름<input name="employeeName" autoComplete="name" required maxLength={50} /></label>
                <label className="field">입사일<input name="hireDate" type="date" required /></label>
                <label className="field">직원번호<input name="employeeId" inputMode="numeric" pattern="[0-9]{8}" maxLength={8} placeholder="입사연도 + 순번 4자리" required /></label>
                <label className="field">주민등록번호<input name="rrn" autoComplete="off" inputMode="numeric" pattern="[0-9]{6}-?[0-9]{7}" maxLength={14} placeholder="000000-0000000" required /></label>
                <label className="field">최종 학력<select name="finalEducation" required>{EDUCATIONS.map((item) => <option key={item}>{item}</option>)}</select></label>
                <label className="field">직군<select name="jobGroup" required>{JOB_GROUPS.map((item) => <option key={item}>{item}</option>)}</select></label>
              </div>
              <p className="help-text field-hint">주민등록번호는 암호화해 저장하며 화면에는 뒷자리를 가려서 표시합니다.</p>
            </> : <>
              {emailField}
              <label className="field">비밀번호<input type="password" name="password" autoComplete="current-password" required /></label>
            </>}
            <button className="primary-button" disabled={busy || checking}>{busy ? '처리 중…' : signup ? '가입하기' : '로그인'}</button>
          </fieldset>
        </form>}
        <p className="auth-switch">{signup || forgot ? <Link to="/login">로그인으로 돌아가기</Link> : <><span>계정이 없으신가요?</span><Link to="/register">회원가입</Link><span className="dot">·</span><Link to="/forgot-password">비밀번호 찾기</Link></>}</p>
      </div>
      <footer className="auth-footer">© 2026 ㈜프람트솔루션 · 사내 업무 시스템</footer>
    </main>
  </div>
}
