import { Link } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import Icon from '../components/Icon'
import { query } from '../services/api'
import { AUTH_LEVELS, authLabel } from '../services/auth'
import { activeDevelopers, addDays, daysBetween, headcount, idleDevelopers, periodProgress, projectStaffing, releasingDevelopers, roleCounts, splitHistory, workforceSummary } from '../services/dashboard'
import { reportAssignments } from '../services/reporting'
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

// Whole-company headcount by job group. Developers also show today's busy/idle split (when staffing is visible);
// other groups are never "waiting for a project", so they only show headcount.
function WorkforcePanel({ summary, idle, showStaffing }) {
  const total = summary.reduce((sum, row) => sum + row.active, 0)
  return <section className="panel side-panel"><h2>인력 현황 <small>재직 {total}명</small></h2>
    <table className="compact-table workforce-table">
      <thead><tr><th>직군</th><th>재직</th>{showStaffing ? <><th>투입 중</th><th>대기</th></> : <th>등급 미정</th>}<th>입사 예정</th></tr></thead>
      <tbody>{summary.map((row) => <tr key={row.jobGroup}><td><strong>{row.jobGroup}</strong></td><td>{row.active}</td>
        {showStaffing ? <><td>{row.busy ?? '—'}</td><td>{row.idle ?? '—'}</td></> : <td>{row.ungraded ?? '—'}</td>}<td>{row.upcoming || '—'}</td></tr>)}</tbody>
    </table>
    {showStaffing && <p className="help-text">투입은 개발 직군만 대상이라 다른 직군은 대기 인원으로 세지 않습니다.</p>}
    {idle && <details className="idle-details"><summary>투입 대기 개발자 {idle.length}명</summary>
      {idle.length ? <ul className="side-list">{idle.map((employee) => <li key={employee.employeeId}><div><strong>{employee.employeeName}</strong><span>{employee.employeeId} · 입사 {employee.hireDate}</span></div><em className="grade">{employee.techGrade || '등급 미정'}</em></li>)}</ul> : <p className="empty-line">모든 재직 개발자가 투입 중입니다.</p>}
    </details>}
  </section>
}

// Executives can do all HR work too, so their dashboard also shows what is waiting on HR.
function HrQueuePanel({ staff, requests, today }) {
  const waiting = staff.filter((employee) => !employee.hasAccount)
  const ungraded = staff.filter((employee) => employee.jobGroup === '개발' && !employee.techGrade && employee.hireDate <= today)
  const items = [
    ['가입 대기', `${waiting.length}명`, '/admin/employees/new'],
    ['기술 요청 검토', `${requests.length}건`, '/admin/skills'],
    ['기술등급 미부여 개발자', `${ungraded.length}명`, '/admin/permissions'],
  ]
  return <section className="panel side-panel"><h2>인사 처리 대기</h2>
    <ul className="side-list">{items.map(([label, value, to]) => <li key={label}><div><strong><Link to={to}>{label}</Link></strong></div><em>{value}</em></li>)}</ul>
  </section>
}

function ManagerDashboard({ user, today }) {
  const projects = useResource('/projects')
  const current = useResource(`/history/assignments${query({ date: today })}`)
  const staff = useResource(`/employees${query({ status: '재직' })}`)
  // Assignments overlapping the next 30 days, to tell who moves on to another project and who will be waiting.
  const upcoming = useResource(`/history/incentive${query({ from: today, to: addDays(today, 30) })}`)
  const requests = useResource('/skills/requests')
  const header = <div className="page-header"><div><p className="eyebrow">OVERVIEW</p><h1>운영 현황</h1><p>{today} 기준 · {user.name}님, 수행 중인 프로젝트와 인력 투입 현황입니다.</p></div>
    <div className="header-actions"><Link className="button ghost" to="/admin/history?mode=date">날짜별 투입 조회</Link><Link className="button primary" to="/projects/new"><Icon name="plus" />새 프로젝트 등록</Link></div></div>
  return <section className="content-page">{header}
    <RemoteState resource={projects}><RemoteState resource={current}><RemoteState resource={staff}><RemoteState resource={upcoming}>{projects.data && current.data && staff.data && upcoming.data && (() => {
      const rows = current.data
      const counts = projects.data.statusCounts
      const staffing = projectStaffing(projects.data.projects, rows)
      const active = activeDevelopers(staff.data.filter((employee) => employee.jobGroup === '개발'), today)
      const workforce = workforceSummary(staff.data, today, rows)
      const idle = idleDevelopers(active, rows)
      const releasing = releasingDevelopers(rows, reportAssignments(upcoming.data), today)
      const ending = releasing.ending
      const roles = roleCounts(rows)
      const maxRole = Math.max(1, ...roles.map((item) => item.count))
      const busy = headcount(rows)
      const rate = active.length ? Math.min(100, Math.round((busy / active.length) * 100)) : 0
      return <>
        <section className="kpi-band" aria-label="주요 지표">
          <div className="kpi"><span>수행 중 프로젝트</span><strong>{counts.IN_PROGRESS ?? 0}<small>개</small></strong><p>예정 {counts.PLANNED ?? 0} · 중단 {counts.SUSPENDED ?? 0} · 종료 {counts.COMPLETED ?? 0}</p></div>
          <div className="kpi"><span>현재 투입 인원</span><strong>{busy}<small>명</small></strong><p>재직 개발자 {active.length}명 중 {rate}%</p></div>
          <div className="kpi"><span>투입 대기 개발자</span><strong>{idle.length}<small>명</small></strong><p>오늘 투입되지 않은 재직 개발자</p></div>
          <div className="kpi"><span>30일 내 투입 종료</span><strong>{releasing.people.length}<small>명</small></strong><p>그중 다음 투입 미정 {releasing.unplanned.length}명 · {addDays(today, 30)}까지</p></div>
        </section>
        <div className="section-heading"><h2>프로젝트별 투입 현황</h2><span>{staffing.length}개 프로젝트 · 오늘 투입 기준</span></div>
        <div className="dash-grid">
          <div className="staffing-list">{staffing.map(({ project, members }) => <StaffingCard key={project.projectId} project={project} members={members} today={today} />)}
            {!staffing.length && <p className="panel empty-state">수행 중인 프로젝트가 없습니다.</p>}</div>
          <aside className="dash-side">
            <section className="panel side-panel"><h2>직무별 투입 인원</h2>
              <p className="help-text">동일 직원은 직무별로 한 번만 집계합니다. 여러 직무를 맡으면 각 직무에 포함됩니다.</p>
              <ul className="bar-list">{roles.map(({ role, count }) => <li key={role}><span>{role}</span><div className="bar"><span style={{ width: `${(count / maxRole) * 100}%` }} /></div><strong>{count}</strong></li>)}</ul>
            </section>
            <section className="panel side-panel"><h2>종료 예정 투입 <small>30일 이내</small></h2>
              <p className="help-text">다음 투입이 정해지지 않은 개발자는 재배치를 검토해 주세요.</p>
              {ending.length ? <ul className="side-list">{ending.slice(0, 6).map((row) => <li key={row.assignmentId}><div><strong>{row.employeeName}{!releasing.continuing.has(row.employeeId) && <span className="state-tag waiting">다음 투입 미정</span>}</strong><span>{row.role} · {row.projectName}</span></div><em>{dDay(today, row.assignEndDate)}</em></li>)}</ul> : <p className="empty-line">30일 안에 끝나는 투입이 없습니다.</p>}
              {ending.length > 6 && <p className="side-more">외 {ending.length - 6}건</p>}
            </section>
            <WorkforcePanel summary={workforce} idle={idle} showStaffing />
            {requests.data && <HrQueuePanel staff={staff.data} requests={requests.data} today={today} />}
          </aside>
        </div>
      </>
    })()}</RemoteState></RemoteState></RemoteState></RemoteState>
  </section>
}

function HrDashboard({ user, today }) {
  const staff = useResource(`/employees${query({ status: '재직' })}`)
  const requests = useResource('/skills/requests')
  const header = <div className="page-header"><div><p className="eyebrow">PEOPLE OVERVIEW</p><h1>인사 현황</h1><p>{today} 기준 · {user.name}님, 입사·가입 대기와 기술 요청 현황입니다.</p></div>
    <div className="header-actions"><Link className="button ghost" to="/admin/skills">기술 관리</Link><Link className="button primary" to="/admin/employees/new"><Icon name="plus" />직원 등록</Link></div></div>
  return <section className="content-page">{header}
    <RemoteState resource={staff}><RemoteState resource={requests}>{staff.data && requests.data && (() => {
      const workforce = workforceSummary(staff.data, today)
      const waiting = staff.data.filter((employee) => !employee.hasAccount)
      const upcoming = staff.data.filter((employee) => employee.hireDate > today).sort((a, b) => a.hireDate.localeCompare(b.hireDate))
      const ungraded = staff.data.filter((employee) => employee.jobGroup === '개발' && !employee.techGrade && employee.hireDate <= today)
      const active = workforce.reduce((sum, row) => sum + row.active, 0)
      return <>
        <section className="kpi-band" aria-label="주요 지표">
          <div className="kpi"><span>재직 인원</span><strong>{active}<small>명</small></strong><p>{workforce.map((row) => `${row.jobGroup} ${row.active}`).join(' · ')}</p></div>
          <div className="kpi"><span>가입 대기</span><strong>{waiting.length}<small>명</small></strong><p>직원번호를 받고 아직 가입하지 않음</p></div>
          <div className="kpi"><span>입사 예정</span><strong>{upcoming.length}<small>명</small></strong><p>{upcoming[0] ? `가장 빠른 입사 ${upcoming[0].hireDate}` : '예정된 입사자 없음'}</p></div>
          <div className="kpi"><span>기술 요청 대기</span><strong>{requests.data.length}<small>건</small></strong><p>승인·병합·반려 검토 필요</p></div>
        </section>
        <div className="dash-grid hr-grid">
          <section className="panel side-panel"><h2>가입 대기 <small>{waiting.length}명</small></h2>
            <p className="help-text">직원번호를 전달해 회원가입을 안내해 주세요.</p>
            {waiting.length ? <ul className="side-list">{waiting.map((employee) => <li key={employee.employeeId}><div><strong>{employee.employeeName} <span className="mono">{employee.employeeId}</span></strong><span>{employee.jobGroup} · {employee.hireDate} 입사{employee.hireDate > today ? ' 예정' : ''}</span></div></li>)}</ul> : <p className="empty-line">모든 재직 직원이 가입했습니다.</p>}
            <Link className="side-link" to="/admin/employees/new">직원 등록 <Icon name="arrow" /></Link>
          </section>
          <section className="panel side-panel"><h2>기술 요청 대기 <small>{requests.data.length}건</small></h2>
            {requests.data.length ? <ul className="side-list">{requests.data.map((request) => <li key={request.skillId}><div><strong>{request.skillName}</strong><span>{request.category} · {request.requestedByName} ({request.requestedByJobGroup}) · {request.createdAt}</span></div><em>{request.holderCount}명</em></li>)}</ul> : <p className="empty-line">검토할 요청이 없습니다.</p>}
            <Link className="side-link" to="/admin/skills">기술 관리 <Icon name="arrow" /></Link>
          </section>
          <WorkforcePanel summary={workforce} />
          <section className="panel side-panel"><h2>기술등급 미부여 개발자 <small>{ungraded.length}명</small></h2>
            <p className="help-text">경력을 확인해 등급을 부여하면 투입 인력 검색에 등급이 표시됩니다.</p>
            {ungraded.length ? <ul className="side-list">{ungraded.map((employee) => <li key={employee.employeeId}><div><strong>{employee.employeeName}</strong><span>{employee.employeeId} · 입사 {employee.hireDate} · 총 경력 {employee.totalCareer || '—'}</span></div></li>)}</ul> : <p className="empty-line">모든 개발자에게 등급이 있습니다.</p>}
            <Link className="side-link" to="/admin/permissions">직원 검색·권한 <Icon name="arrow" /></Link>
          </section>
        </div>
      </>
    })()}</RemoteState></RemoteState>
  </section>
}

function EmployeeDashboard({ user, today }) {
  const profile = useResource('/me')
  const history = useResource('/history/me')
  const me = profile.data || user
  return <section className="content-page">
    <div className="page-header"><div><p className="eyebrow">MY WORKSPACE</p><h1>{me.employeeName || user.name}님, 안녕하세요.</h1><p>{today} 기준 · {me.jobGroup} 직군 · {authLabel(me.authLevel)}</p></div>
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
            <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>직무</th><th>투입 기간</th><th>상태</th></tr></thead><tbody>
              {recent.map((row) => { const state = row.assignEndDate < today ? ['COMPLETED', '투입 종료'] : row.assignStartDate > today ? ['PLANNED', '예정'] : ['IN_PROGRESS', '투입 중']
                return <tr key={row.assignmentId}><td><strong>{row.projectName}</strong><br />{row.projectId}</td><td>{row.role}</td><td>{row.assignStartDate} ~ {row.assignEndDate}</td><td><span className={`status-chip ${state[0]}`}>{state[1]}</span></td></tr> })}
              {!recent.length && <tr><td colSpan={4} className="empty-cell">아직 참여한 프로젝트가 없습니다.</td></tr>}
            </tbody></table></div>
          </section>
          <aside className="dash-side">
            <section className="panel side-panel"><h2>보유 기술</h2>
              <RemoteState resource={profile}>{me.skills?.length ? <ul className="skill-list">{me.skills.map((skill) => <li key={skill.skillId}>{skill.skillName}{skill.status === '검토중' && <em className="pending-tag">검토중</em>}</li>)}</ul> : <p className="empty-line">등록된 기술이 없습니다.</p>}</RemoteState>
              <Link className="side-link" to="/me?tab=skills">기술·경력 관리 <Icon name="arrow" /></Link>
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
  if (user.authLevel === AUTH_LEVELS.MANAGER) return <ManagerDashboard user={user} today={today} />
  if (user.authLevel === AUTH_LEVELS.HR) return <HrDashboard user={user} today={today} />
  return <EmployeeDashboard user={user} today={today} />
}
