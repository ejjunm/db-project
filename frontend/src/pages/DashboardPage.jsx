import { Link } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import Icon from '../components/Icon'
import { query } from '../services/api'
import { AUTH_LEVELS } from '../services/auth'
import { addDays, daysBetween, endingSoon, headcount, idleDevelopers, periodProgress, projectStaffing, roleCounts, splitHistory } from '../services/dashboard'
import { todaySeoul } from '../services/domain'

const dDay = (today, date) => { const days = daysBetween(today, date); return days === 0 ? 'D-DAY' : `D-${days}` }
const shortDate = (date) => date.slice(2).replaceAll('-', '.')

function Progress({ start, end, today, label = '진행' }) {
  const value = periodProgress(start, end, today)
  return <div className="progress-block">
    <div className="progress" role="progressbar" aria-valuenow={value} aria-valuemin={0} aria-valuemax={100} aria-label={`${label} ${value}%`}><span style={{ width: `${value}%` }} /></div>
    <div className="progress-meta"><span>{label} {value}%</span><span>종료까지 {dDay(today, end)}</span></div>
  </div>
}

function StaffingCard({ project, members, today }) {
  const rows = members.flatMap((member) => member.assignments)
  return <article className="panel staffing-card">
    <header>
      <div><span className="project-id">{project.projectId}</span><h3><Link to={`/projects/${project.projectId}`}>{project.projectName}</Link></h3><p>{project.customerName} · {project.startDate} ~ {project.actualEndDate}</p></div>
      <div className="headcount"><strong>{members.length}</strong><span>명 투입</span></div>
    </header>
    <Progress start={project.startDate} end={project.actualEndDate} today={today} />
    {rows.length ? <div className="table-scroll"><table className="compact-table">
      <thead><tr><th>이름</th><th>직무</th><th>투입 기간</th><th>남은 기간</th></tr></thead>
      <tbody>{rows.map((row) => <tr key={row.assignmentId}><td><strong>{row.employeeName}</strong></td><td><span className={`role-chip ${row.role === 'PM' ? 'pm' : ''}`}>{row.role}</span></td><td>{shortDate(row.assignStartDate)} ~ {shortDate(row.assignEndDate)}</td><td>{dDay(today, row.assignEndDate)}</td></tr>)}</tbody>
    </table></div> : <p className="empty-line">오늘 투입된 인원이 없습니다.</p>}
    <footer><Link to={`/projects/${project.projectId}/assignments`}>인력 배정 관리 <Icon name="arrow" /></Link></footer>
  </article>
}

function ManagerDashboard({ user, today }) {
  const projects = useResource('/projects')
  const current = useResource(`/history/assignments${query({ date: today })}`)
  const developers = useResource(`/employees${query({ jobGroup: '개발', status: '재직' })}`)
  const header = <div className="page-header"><div><p className="eyebrow">OVERVIEW</p><h1>운영 현황</h1><p>{today} 기준 · {user.name}님, 수행 중인 프로젝트와 인력 투입 현황입니다.</p></div>
    <div className="header-actions"><Link className="button ghost" to="/admin/history?mode=date">날짜별 투입 조회</Link><Link className="button primary" to="/projects/new"><Icon name="plus" />새 프로젝트 등록</Link></div></div>
  return <section className="content-page">{header}
    <RemoteState resource={projects}><RemoteState resource={current}><RemoteState resource={developers}>{projects.data && current.data && developers.data && (() => {
      const rows = current.data
      const counts = projects.data.statusCounts
      const staffing = projectStaffing(projects.data.projects, rows)
      const idle = idleDevelopers(developers.data, rows)
      const ending = endingSoon(rows, today)
      const roles = roleCounts(rows)
      const maxRole = Math.max(1, ...roles.map((item) => item.count))
      const busy = headcount(rows)
      const rate = developers.data.length ? Math.min(100, Math.round((busy / developers.data.length) * 100)) : 0
      return <>
        <section className="kpi-band" aria-label="주요 지표">
          <div className="kpi"><span>수행 중 프로젝트</span><strong>{counts.IN_PROGRESS ?? 0}<small>개</small></strong><p>예정 {counts.PLANNED ?? 0} · 중단 {counts.SUSPENDED ?? 0} · 종료 {counts.COMPLETED ?? 0}</p></div>
          <div className="kpi"><span>현재 투입 인원</span><strong>{busy}<small>명</small></strong><p>재직 개발자 {developers.data.length}명 중 {rate}%</p></div>
          <div className="kpi"><span>투입 대기 개발자</span><strong>{idle.length}<small>명</small></strong><p>오늘 투입되지 않은 재직 개발자</p></div>
          <div className="kpi"><span>30일 내 종료 투입</span><strong>{ending.length}<small>건</small></strong><p>{addDays(today, 30)}까지 종료 예정</p></div>
        </section>
        <div className="section-heading"><h2>프로젝트별 투입 현황</h2><span>{staffing.length}개 프로젝트 · 오늘 투입 기준</span></div>
        <div className="dash-grid">
          <div className="staffing-list">{staffing.map(({ project, members }) => <StaffingCard key={project.projectId} project={project} members={members} today={today} />)}
            {!staffing.length && <p className="panel empty-state">수행 중인 프로젝트가 없습니다.</p>}</div>
          <aside className="dash-side">
            <section className="panel side-panel"><h2>직무별 투입 인원</h2>
              <ul className="bar-list">{roles.map(({ role, count }) => <li key={role}><span>{role}</span><div className="bar"><span style={{ width: `${(count / maxRole) * 100}%` }} /></div><strong>{count}</strong></li>)}</ul>
            </section>
            <section className="panel side-panel"><h2>종료 예정 투입 <small>30일 이내</small></h2>
              {ending.length ? <ul className="side-list">{ending.slice(0, 6).map((row) => <li key={row.assignmentId}><div><strong>{row.employeeName}</strong><span>{row.role} · {row.projectName}</span></div><em>{dDay(today, row.assignEndDate)}</em></li>)}</ul> : <p className="empty-line">30일 안에 끝나는 투입이 없습니다.</p>}
              {ending.length > 6 && <p className="side-more">외 {ending.length - 6}건</p>}
            </section>
            <section className="panel side-panel"><h2>투입 대기 개발자 <small>{idle.length}명</small></h2>
              {idle.length ? <ul className="side-list">{idle.slice(0, 8).map((employee) => <li key={employee.employeeId}><div><strong>{employee.employeeName}</strong><span>{employee.employeeId} · 입사 {employee.hireDate}</span></div><em className="grade">{employee.techGrade || '등급 미정'}</em></li>)}</ul> : <p className="empty-line">모든 재직 개발자가 투입 중입니다.</p>}
              <Link className="side-link" to="/admin/permissions">직원 검색 <Icon name="arrow" /></Link>
            </section>
          </aside>
        </div>
      </>
    })()}</RemoteState></RemoteState></RemoteState>
  </section>
}

function EmployeeDashboard({ user, today }) {
  const profile = useResource('/me')
  const history = useResource('/history/me')
  const me = profile.data || user
  return <section className="content-page">
    <div className="page-header"><div><p className="eyebrow">MY WORKSPACE</p><h1>{me.employeeName || user.name}님, 안녕하세요.</h1><p>{today} 기준 · {me.jobGroup} 직군 · {me.authLevel}</p></div>
      <div className="header-actions"><Link className="button ghost" to="/me">내 정보·경력</Link><Link className="button primary" to="/evaluations/new"><Icon name="pen" />평가 작성</Link></div></div>
    <RemoteState resource={history}>{history.data && (() => {
      const { current, upcoming, past } = splitHistory(history.data, today)
      const projectCount = new Set(history.data.map((row) => row.projectId)).size
      const recent = [...current, ...upcoming, ...past].slice(0, 6)
      return <>
        <section className="now-card">
          <p className="eyebrow">{current.length ? 'NOW ON PROJECT' : 'NO ACTIVE PROJECT'}</p>
          {current.length ? current.map((row) => <div className="now-item" key={row.assignmentId}>
            <h2>{row.projectName}</h2>
            <p><span className="role-chip">{row.role}</span>{row.projectId} · {row.assignStartDate} ~ {row.assignEndDate}</p>
            <Progress start={row.assignStartDate} end={row.assignEndDate} today={today} label="투입 진행" />
          </div>) : <div className="now-item"><h2>현재 투입 중인 프로젝트가 없습니다.</h2>
            <p>{upcoming.length ? `다음 투입 예정: ${upcoming[0].projectName} · ${upcoming[0].role} · ${upcoming[0].assignStartDate} 시작` : '투입이 확정되면 이곳에 표시됩니다.'}</p></div>}
        </section>
        <div className="summary-grid four">
          <div className="summary-card"><span>참여 프로젝트</span><strong>{projectCount}</strong></div>
          <div className="summary-card"><span>총 경력</span><strong className="text-value">{me.totalCareer || '—'}</strong></div>
          <div className="summary-card"><span>보유 기술</span><strong>{me.skills?.length ?? '—'}</strong></div>
          <div className="summary-card"><span>기술 등급</span><strong className="text-value">{me.techGrade || '미정'}</strong></div>
        </div>
        <div className="dash-grid">
          <section className="panel table-panel"><div className="panel-heading"><div><h2>최근 참여 이력</h2><p>투입 중 · 예정 · 종료 순</p></div><Link className="button ghost compact" to="/me/history">전체 이력</Link></div>
            <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>직무</th><th>투입 기간</th><th>상태</th><th /></tr></thead><tbody>
              {recent.map((row) => { const state = row.assignEndDate < today ? ['COMPLETED', '종료'] : row.assignStartDate > today ? ['PLANNED', '예정'] : ['IN_PROGRESS', '투입 중']
                return <tr key={row.assignmentId}><td><strong>{row.projectName}</strong><br />{row.projectId}</td><td>{row.role}</td><td>{row.assignStartDate} ~ {row.assignEndDate}</td><td><span className={`status-chip ${state[0]}`}>{state[1]}</span></td>
                  <td>{state[0] === 'COMPLETED' && <Link to={`/evaluations/new?projectId=${encodeURIComponent(row.projectId)}`}>평가 작성 →</Link>}</td></tr> })}
              {!recent.length && <tr><td colSpan={5} className="empty-cell">아직 참여한 프로젝트가 없습니다.</td></tr>}
            </tbody></table></div>
          </section>
          <aside className="dash-side">
            <section className="panel side-panel"><h2>보유 기술</h2>
              <RemoteState resource={profile}>{me.skills?.length ? <ul className="skill-list">{me.skills.map((skill) => <li key={skill.skillId}>{skill.skillName}</li>)}</ul> : <p className="empty-line">등록된 기술이 없습니다.</p>}</RemoteState>
              <Link className="side-link" to="/me">기술·경력 관리 <Icon name="arrow" /></Link>
            </section>
            <section className="panel side-panel"><h2>평가 안내</h2>
              <p className="side-text">프로젝트 실제 종료일 다음 날부터 평가를 등록할 수 있습니다. 팀원은 동료평가, PM은 PM평가와 고객평가 입력을 담당합니다.</p>
              <Link className="side-link" to="/evaluations/me">내가 작성한 평가 <Icon name="arrow" /></Link>
            </section>
          </aside>
        </div>
      </>
    })()}</RemoteState>
  </section>
}

export default function DashboardPage({ user }) {
  const today = todaySeoul()
  return user.authLevel === AUTH_LEVELS.MANAGER ? <ManagerDashboard user={user} today={today} /> : <EmployeeDashboard user={user} today={today} />
}
