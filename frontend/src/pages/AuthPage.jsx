import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { DEMO_ACCOUNTS, login, register } from '../services/auth'

const content = {
  login: { step: '다시 오신 것을 환영합니다', title: '로그인', subtitle: '하나의 공간에서 팀과 함께 업무를 이어가세요.', action: '로그인' },
  register: { step: '함께 시작하기', title: '계정 만들기', subtitle: '계정을 만들고 팀의 업무 관리를 시작하세요.', action: '회원가입' },
  'forgot-password': { step: '계정 지원', title: '비밀번호를 잊으셨나요?', subtitle: '가입한 이메일을 입력하면 비밀번호 재설정을 요청할 수 있습니다.', action: '비밀번호 재설정 요청' },
}

export default function AuthPage({ mode, onLogin }) {
  const navigate = useNavigate()
  const location = useLocation()
  const [email, setEmail] = useState(location.state?.email || '')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState(location.state?.registered
    ? '테스트 계정이 생성되었습니다. 지금 로그인할 수 있으며, 페이지를 새로고침하면 계정이 삭제됩니다.' : '')
  const copy = content[mode]

  function handleSubmit(event) {
    event.preventDefault()
    setError('')
    setNotice('')
    const data = new FormData(event.currentTarget)
    try {
      if (mode === 'login') {
        onLogin(login(email, password))
        navigate('/', { replace: true })
      } else if (mode === 'register') {
        const registeredEmail = register({ name: data.get('name'), email, password, confirmation: data.get('confirmation') })
        navigate('/login', { replace: true, state: { registered: true, email: registeredEmail } })
      } else {
        setNotice('이메일은 전송되지 않았습니다. 비밀번호 찾기 기능은 백엔드 연결 후 사용할 수 있습니다. 테스트 계정으로 로그인해 주세요.')
      }
    } catch (failure) { setError(failure.message) }
  }

  return (
    <div className="auth-layout">
      <main className="auth-main">
        <div className="auth-topline">
          <Link className="brand" to="/login">
            <span className="brand-symbol">D</span>
            <span>DB Project<span className="brand-caption">TEAM WORKSPACE</span></span>
          </Link>
          <span className="demo-badge">데모 버전</span>
        </div>
        <div className="auth-form-wrap">
          <p className="eyebrow">{copy.step}</p><h2>{copy.title}</h2>
          <p className="auth-subtitle">{copy.subtitle}</p>
          {error && <div className="form-message error" role="alert">{error}</div>}
          {notice && <div className="form-message" role="status">{notice}</div>}
          <form onSubmit={handleSubmit}>
            {mode === 'register' && <label className="field">이름<input name="name" autoComplete="name" placeholder="홍길동" required maxLength={100} /></label>}
            <label className="field">이메일<input name="email" type="email" autoComplete="email" placeholder="user@company.com" value={email} onChange={(event) => setEmail(event.target.value)} required /></label>
            {mode !== 'forgot-password' && <>
              <div className="field">
                <div className="field-heading"><label htmlFor="password">비밀번호</label>{mode === 'login' && <Link to="/forgot-password">비밀번호 찾기</Link>}</div>
                <div className="password-field"><input id="password" name="password" type={showPassword ? 'text' : 'password'} 
                                                            autoComplete={mode === 'register' ? 'new-password' : 'current-password'} 
                                                            placeholder={mode === 'register' ? '8자 이상 입력해 주세요' : '비밀번호를 입력해 주세요'} value={password} 
                                                            onChange={(event) => setPassword(event.target.value)} required minLength={mode === 'register' ? 8 : undefined} 
                                                            /><button type="button" aria-label={showPassword ? '비밀번호 숨기기' : '비밀번호 표시'} 
                                                            aria-pressed={showPassword} onClick={() => setShowPassword(!showPassword)}>{showPassword ? '숨기기' : '보기'}</button></div>
              </div>
              {mode === 'register' && <label className="field">비밀번호 확인<input name="confirmation" type={showPassword ? 'text' : 'password'} autoComplete="new-password" placeholder="비밀번호를 다시 입력해 주세요" required minLength={8} /></label>}
            </>}
            <button className="primary-button" type="submit">{copy.action}<span aria-hidden="true">→</span></button>
          </form>
          <p className="auth-switch">{mode === 'login' ? <>계정이 없으신가요? <Link to="/register">회원가입</Link></> : <Link to="/login">← 로그인으로 돌아가기</Link>}</p>
          {mode === 'login' && <div className="demo-account"><strong>권한별 테스트 계정</strong><div className="demo-account-list">{DEMO_ACCOUNTS.map((account) => <button className="demo-account-option" type="button" key={account.email} onClick={() => {
            setEmail(account.email)
            setPassword(account.password)
            setError('')
          }}><span><b>{account.authLevel}</b><small>{account.email}<br />{account.password}</small></span><span>입력 →</span></button>)}</div></div>}
          <p className="auth-disclaimer">아직 서버에 연결되지 않았습니다. 실제 비밀번호를 입력하지 말고 테스트 정보만 사용해 주세요. 테스트로 등록한 계정은 페이지를 새로고침할 때까지 유지됩니다.</p>
        </div>
        <footer className="auth-footer">DB Project <span>팀 협업을 위한 공간입니다.</span></footer>
      </main>
    </div>
  )
}
