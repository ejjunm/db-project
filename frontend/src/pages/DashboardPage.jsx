import { Link } from 'react-router'
import { hasPermission, PERMISSIONS } from '../services/permissions'

export default function DashboardPage({ user, permissions }) {
  const canViewProjects = hasPermission(permissions, PERMISSIONS.PROJECT_VIEW)
  const canCreateProjects = hasPermission(permissions, PERMISSIONS.PROJECT_CREATE)
  const canManageAssignments = hasPermission(permissions, PERMISSIONS.ASSIGNMENT_MANAGE)
  const canViewProfile = hasPermission(permissions, PERMISSIONS.PROFILE_VIEW)
  const canViewHistory = hasPermission(permissions, PERMISSIONS.HISTORY_VIEW)
  const canViewEvaluations = hasPermission(permissions, PERMISSIONS.EVALUATION_VIEW)
  const primaryPath = canViewProjects ? '/projects' : canViewProfile ? '/me' : '/dashboard'

  return (
    <>
      <div className="dashboard-heading"><div><p className="eyebrow">대시보드</p><h1>{user.name}님, 환영합니다.</h1><p>{user.authLevel} 권한으로 로그인했습니다.</p></div><span className="demo-badge">TEAM WORKSPACE</span></div>
      <section className="welcome-card"><div><p className="eyebrow">더 효율적인 협업</p><h2>좋은 프로젝트는<br />좋은 팀에서 시작됩니다.</h2><p>부여된 메뉴 권한에 따라 필요한 업무를 시작하세요.</p><Link className="light-button" to={primaryPath}>{canViewProjects ? '프로젝트 살펴보기' : '내 업무 확인하기'} <span aria-hidden="true">→</span></Link></div><div className="welcome-art" aria-hidden="true"><span>01</span><p>연결<br />& 협업</p></div></section>
      <div className="section-heading"><h2>업무 시작하기</h2><span>자주 사용하는 메뉴</span></div>
      <div className="quick-actions">
        {canViewProjects && <Link to="/projects"><span className="action-icon">▤</span><h3>프로젝트 목록</h3><p>프로젝트와 상세 정보를 확인합니다.</p><span className="action-link">프로젝트 보기 →</span></Link>}
        {canCreateProjects && <Link to="/projects/new"><span className="action-icon">+</span><h3>새 프로젝트</h3><p>새 프로젝트를 생성하고 설정합니다.</p><span className="action-link">프로젝트 생성 →</span></Link>}
        {canManageAssignments && <Link to="/projects"><span className="action-icon">⇄</span><h3>인력 배정</h3><p>프로젝트를 선택한 뒤 참여할 구성원을 배정합니다.</p><span className="action-link">프로젝트 선택 →</span></Link>}
        {canViewProfile && <Link to="/me"><span className="action-icon">○</span><h3>내 정보</h3><p>계정과 현재 권한 정보를 확인합니다.</p><span className="action-link">내 정보 보기 →</span></Link>}
        {canViewHistory && <Link to="/me/history"><span className="action-icon">↗</span><h3>내 참여 이력</h3><p>내가 참여한 프로젝트 이력을 확인합니다.</p><span className="action-link">참여 이력 보기 →</span></Link>}
        {canViewEvaluations && <Link to="/evaluations/me"><span className="action-icon">✓</span><h3>내 평가</h3><p>내가 작성하거나 입력한 평가를 확인합니다.</p><span className="action-link">평가 보기 →</span></Link>}
        {hasPermission(permissions, PERMISSIONS.EVALUATION_CREATE) && <Link to="/evaluations/new"><span className="action-icon">✎</span><h3>평가 작성</h3><p>참여한 프로젝트의 동료·PM·고객 평가를 작성합니다.</p><span className="action-link">프로젝트 선택 →</span></Link>}
        {hasPermission(permissions, PERMISSIONS.CUSTOMER_MANAGE) && <Link to="/customers"><span className="action-icon">▣</span><h3>고객사·담당자</h3><p>프로젝트 발주처와 고객 담당자를 관리합니다.</p><span className="action-link">고객사 관리 →</span></Link>}
        {hasPermission(permissions, PERMISSIONS.INCENTIVE_VIEW) && <Link to="/admin/incentive"><span className="action-icon">₩</span><h3>인센티브 기초자료</h3><p>투입 이력과 평가 평균, 총 경력을 조회합니다.</p><span className="action-link">자료 조회 →</span></Link>}
      </div>
      <div className="notice">프로젝트 관리 기능은 경영진 계정에서 사용할 수 있습니다.</div>
    </>
  )
}
