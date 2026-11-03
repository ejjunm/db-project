import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { login, register } from '../services/auth'
import { api, query } from '../services/api'
import { EDUCATIONS, JOB_GROUPS, passwordError } from '../services/domain'

export default function AuthPage({ mode, onLogin }) {
  const navigate = useNavigate()
  const location = useLocation()
  const [email, setEmail] = useState(location.state?.email || '')
  const [error, setError] = useState('')
  const [notice, setNotice] = useState(location.state?.registered ? '가입이 완료되었습니다. 로그인해 주세요.' : '')
  const [busy, setBusy] = useState(false)
  const [checking, setChecking] = useState(false)
  const signup = mode === 'register'
  const forgot = mode === 'forgot-password'
  async function checkEmail() {
    setError(''); setNotice(''); setChecking(true)
    try {
      const result = await api(`/auth/login-id/check${query({ loginId: email.trim().toLowerCase() })}`, { anonymous: true })
      setNotice(result.available ? '사용 가능한 이메일입니다. 최종 중복 확인은 가입할 때 진행됩니다.' : '이미 사용 중인 이메일입니다.')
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
  return <div className="auth-layout"><main className="auth-main">
    <Link className="brand" to="/login"><span className="brand-symbol">D</span><span>DB Project</span></Link>
    <div className="auth-form-wrap"><p className="eyebrow">TEAM WORKSPACE</p><h1>{forgot ? '비밀번호 초기화 안내' : signup ? '회원가입' : '로그인'}</h1>
      {error && <p className="form-message error" role="alert">{error}</p>}
      {notice && <p className="form-message" role="status">{notice}</p>}
      {forgot ? <p>비밀번호를 잊으셨다면 경영진 담당자에게 초기화를 요청해 주세요. 발급받은 임시 비밀번호로 로그인한 뒤 내 정보에서 변경할 수 있습니다.</p> : <form onSubmit={submit}>
        <fieldset disabled={busy || checking}>
          <label className="field">이메일<input name="loginId" type="email" autoComplete="username" value={email} onChange={(event) => { setEmail(event.target.value); setNotice('') }} required /></label>
          {signup && <><button type="button" className="button ghost compact" onClick={checkEmail}>{checking ? '확인 중…' : '이메일 중복 확인'}</button>
            <label className="field">이름<input name="employeeName" autoComplete="name" required maxLength={50} /></label>
            <label className="field">직원번호<input name="employeeId" inputMode="numeric" pattern="[0-9]{8}" maxLength={8} placeholder="발급받은 8자리 직원번호" required /></label>
            <label className="field">주민등록번호<input name="rrn" autoComplete="off" inputMode="numeric" pattern="[0-9]{6}-?[0-9]{7}" maxLength={14} placeholder="000000-0000000" required /></label>
            <label className="field">최종 학력<select name="finalEducation" required>{EDUCATIONS.map((item) => <option key={item}>{item}</option>)}</select></label>
            <label className="field">입사일<input name="hireDate" type="date" required /></label>
            <label className="field">직군<select name="jobGroup" required>{JOB_GROUPS.map((item) => <option key={item}>{item}</option>)}</select></label></>}
          <label className="field">비밀번호<input type="password" name="password" autoComplete={signup ? 'new-password' : 'current-password'} required minLength={signup ? 8 : undefined} maxLength={signup ? 64 : undefined} /></label>
          {signup && <><p className="help-text">영문·숫자·특수문자 포함 8~64자, 공백 제외</p><label className="field">비밀번호 확인<input name="confirmation" type="password" autoComplete="new-password" required minLength={8} maxLength={64} /></label></>}
          <button className="primary-button" disabled={busy || checking}>{busy ? '처리 중…' : signup ? '가입하기' : '로그인'}</button>
        </fieldset>
      </form>}
      <p className="auth-switch">{signup || forgot ? <Link to="/login">로그인으로 돌아가기</Link> : <><Link to="/register">회원가입</Link> · <Link to="/forgot-password">비밀번호 찾기</Link></>}</p>
    </div></main></div>
}
