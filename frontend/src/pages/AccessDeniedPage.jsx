import { Link } from 'react-router'
import { authLabel } from '../services/auth'

export default function AccessDeniedPage({ user }) {
  return (
    <section className="access-denied panel">
      <span className="denied-code">403</span>
      <p className="eyebrow">ACCESS DENIED</p>
      <h1>접근 권한이 없습니다.</h1>
      <p><strong>{authLabel(user.authLevel)}</strong> 계정에는 이 화면의 사용 권한이 없습니다.<br />필요한 경우 인사 담당자에게 권한을 요청해 주세요.</p>
      <div className="access-actions">
        <Link className="button primary" to="/">대시보드로 이동</Link>
        <Link className="button ghost" to="/me">내 정보 확인</Link>
      </div>
    </section>
  )
}
