const pageContent = {
  profile: {
    eyebrow: '내 계정',
    title: '내 정보',
    description: '로그인한 계정과 현재 부여된 권한을 확인합니다.',
  },
  history: {
    eyebrow: '프로젝트 참여',
    title: '내 참여 이력',
    description: '내가 참여한 프로젝트와 담당 역할을 확인하는 화면입니다.',
  },
  evaluations: {
    eyebrow: '동료 평가',
    title: '내가 작성한 평가',
    description: '내가 작성한 동료 평가 목록을 확인하는 화면입니다.',
  },
}

export default function MyWorkspacePage({ user, mode }) {
  const content = pageContent[mode]

  return (
    <div className="content-page narrow-page">
      <div className="page-header"><div><p className="eyebrow">{content.eyebrow}</p><h1>{content.title}</h1><p>{content.description}</p></div></div>
      {mode === 'profile' ? <section className="panel profile-panel">
        <div><span>이름</span><strong>{user.name}</strong></div>
        <div><span>이메일</span><strong>{user.email}</strong></div>
        <div><span>권한</span><strong>{user.authLevel}</strong></div>
      </section> : <section className="panel empty-state workspace-empty">
        <strong>표시할 데이터가 아직 없습니다.</strong>
        <p>백엔드 API가 연결되면 로그인한 사용자의 데이터만 이곳에 표시됩니다.</p>
      </section>}
      <div className="notice">현재 화면은 권한과 이동 흐름을 확인하기 위한 데모입니다.</div>
    </div>
  )
}
