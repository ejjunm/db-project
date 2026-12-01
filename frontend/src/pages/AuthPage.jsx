import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { BrandMark } from '../layouts/MainLayout'
import { authLabel, login, register, verifySignup } from '../services/auth'
import { api, query } from '../services/api'
import { passwordError } from '../services/domain'
import { inviteCodeValue } from '../services/employeeForms'

const TITLES = {
  login: ['SIGN IN', '로그인', '사내 계정(이메일)으로 로그인해 주세요.'],
  register: ['SIGN UP', '회원가입', '인사 담당자에게 받은 직원번호와 초대 코드로 본인 확인을 한 뒤 계정을 만듭니다.'],
  'forgot-password': ['PASSWORD', '비밀번호 초기화 안내', '비밀번호는 인사 담당자가 초기화합니다.'],
}

// One-click sign-in for the class demo. Shown on the dev server (npm run dev) or when VITE_DEMO_LOGIN=true;
// a production build leaves it out so real users never see shared passwords.
const DEMO_LOGIN = import.meta.env.DEV || import.meta.env.VITE_DEMO_LOGIN === 'true'
const DEMO_ACCOUNTS = [
  { role: '경영진', name: '전종훈', note: '사업본부장 · 전체 기능', email: 'jeonjonghoon@prampt.co.kr', password: 'Manager123!' },
  { role: '인사관리', name: '문수연', note: '경영지원실 인사 · 직원 등록', email: 'moonsooyeon@prampt.co.kr', password: 'Employee123!' },
  { role: '일반직원', name: '송기훈', note: '개발 · PM 평가 시연', email: 'songkihoon@prampt.co.kr', password: 'Employee123!' },
]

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
  // Sign-up step 1 result: the HR record the visitor proved to be (invite code kept only in memory for step 2).
  const [identity, setIdentity] = useState(null)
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
  async function verify(event) {
    event.preventDefault()
    if (busy) return
    setError(''); setNotice('')
    const form = Object.fromEntries(new FormData(event.currentTarget))
    const body = { employeeId: form.employeeId.trim(), employeeName: form.employeeName.trim(), inviteCode: inviteCodeValue(form.inviteCode) }
    if (!/^\d{8}$/.test(body.employeeId) || body.employeeId.endsWith('0000')) { setError('직원번호는 입사연도 4자리와 순번 4자리입니다. 인사 담당자에게 받은 번호를 확인해 주세요.'); return }
    if (!body.employeeName) { setError('이름을 입력해 주세요.'); return }
    if (!/^[A-Z0-9]{8}$/.test(body.inviteCode)) { setError('초대 코드는 영문·숫자 8자리입니다 (예: ABCD-2345). 인사 담당자에게 받은 코드를 확인해 주세요.'); return }
    setBusy(true)
    try {
      setIdentity({ ...(await verifySignup(body)), inviteCode: body.inviteCode })
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function demoLogin(account) {
    if (busy) return
    setError(''); setNotice(''); setBusy(true)
    try {
      onLogin(await login(account.email, account.password))
      navigate('/', { replace: true })
    } catch (failure) { setError(failure.message); setBusy(false) }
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
    }
    setBusy(true)
    try {
      if (signup) {
        await register({ employeeId: identity.employeeId, employeeName: identity.employeeName, inviteCode: identity.inviteCode, loginId, password: form.password })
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
  const verifyForm = <form onSubmit={verify}><fieldset disabled={busy}>
    <ol className="step-track" aria-label="가입 단계"><li className="current">본인 확인</li><li>계정 만들기</li></ol>
    <label className="field">직원번호<input name="employeeId" inputMode="numeric" pattern="[0-9]{8}" maxLength={8} placeholder="인사 담당자에게 받은 8자리" required autoFocus /></label>
    <label className="field">이름<input name="employeeName" autoComplete="name" required maxLength={50} /></label>
    <label className="field">초대 코드<input name="inviteCode" autoComplete="one-time-code" autoCapitalize="characters" spellCheck={false} maxLength={9} placeholder="ABCD-2345" required /></label>
    <p className="help-text field-hint">초대 코드는 인사 담당자가 직원 등록 때 발급해 개인 연락처로 전달한 1회용 코드입니다. 발급일부터 14일간 쓸 수 있고, 잃어버렸거나 만료됐다면 인사 담당자에게 재발급을 요청해 주세요. 주민등록번호는 입력하지 않습니다.</p>
    <button className="primary-button">{busy ? '확인 중…' : '본인 확인'}</button>
  </fieldset></form>
  const accountForm = <form onSubmit={submit}><fieldset disabled={busy || checking}>
    <ol className="step-track" aria-label="가입 단계"><li className="done">본인 확인</li><li className="current">계정 만들기</li></ol>
    {identity && <dl className="identity-card">{[['직원번호', identity.employeeId], ['이름', identity.employeeName], ['입사일', identity.hireDate], ['직군', identity.jobGroup]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value}</dd></div>)}</dl>}
    {emailField}
    <div className="form-grid">
      <label className="field">비밀번호<input type="password" name="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label>
      <label className="field">비밀번호 확인<input name="confirmation" type="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label>
    </div>
    <p className="help-text field-hint">영문·숫자·특수문자 포함 8~64자, 공백 제외</p>
    <button className="primary-button">{busy ? '처리 중…' : '가입하기'}</button>
    <button type="button" className="button ghost full step-back" onClick={() => { setIdentity(null); setError('') }}>다른 직원번호로 다시 확인</button>
  </fieldset></form>
  return <div className="auth-layout">
    <AuthHero />
    <main className="auth-main">
      <div className="auth-form-wrap">
        <p className="eyebrow">{eyebrow}</p><h2>{title}</h2><p className="auth-subtitle">{subtitle}</p>
        {error && <p className="form-message error" role="alert">{error}</p>}
        {notice && <p className="form-message success" role="status">{notice}</p>}
        {forgot ? <div className="form-note column"><p>비밀번호를 잊으셨다면 인사 담당자에게 초기화를 요청해 주세요.</p><p>발급받은 임시 비밀번호로 로그인한 뒤 <strong>내 정보·경력</strong>에서 새 비밀번호로 변경할 수 있습니다.</p></div>
          : signup ? (identity ? accountForm : verifyForm)
            : <form onSubmit={submit}><fieldset disabled={busy}>
              {emailField}
              <label className="field">비밀번호<input type="password" name="password" autoComplete="current-password" required /></label>
              <button className="primary-button">{busy ? '처리 중…' : '로그인'}</button>
            </fieldset></form>}
        {DEMO_LOGIN && mode === 'login' && <section className="demo-login" aria-label="시연용 계정">
          <p className="demo-login-title">시연용 계정으로 바로 로그인</p>
          <div className="demo-login-list">{DEMO_ACCOUNTS.map((account) => <button key={account.email} type="button" disabled={busy} onClick={() => demoLogin(account)}>
            <span className="demo-role">{authLabel(account.role)}</span><strong>{account.name}</strong><small>{account.note}</small>
          </button>)}</div>
        </section>}
        <p className="auth-switch">{signup || forgot ? <Link to="/login">로그인으로 돌아가기</Link> : <><span>계정이 없으신가요?</span><Link to="/register">회원가입</Link><span className="dot">·</span><Link to="/forgot-password">비밀번호 찾기</Link></>}</p>
        {signup && !identity && <p className="auth-note">아직 직원번호·초대 코드를 받지 못했다면 인사 담당자에게 입사 등록을 요청해 주세요.</p>}
      </div>
      <footer className="auth-footer">© 2026 ㈜프람트솔루션 · 사내 업무 시스템</footer>
    </main>
  </div>
}
