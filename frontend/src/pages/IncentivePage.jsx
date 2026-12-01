import { Fragment, useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { query } from '../services/api'
import { EVALUATION_TYPES, todaySeoul } from '../services/domain'
import { getUserPermissions, hasPermission, PERMISSIONS } from '../services/permissions'
import { downloadCsv, incentiveCsv, incentivePresets, incentiveSummary, periodError } from '../services/reporting'

const SORTS = {
  id: ['직원번호순', (a, b) => a.employee.employeeId.localeCompare(b.employee.employeeId)],
  work: ['업무 평균 높은 순', (a, b) => (b.workAverage ?? -1) - (a.workAverage ?? -1)],
  comm: ['소통 평균 높은 순', (a, b) => (b.commAverage ?? -1) - (a.commAverage ?? -1)],
  projects: ['참여 프로젝트 많은 순', (a, b) => b.projectCount - a.projectCount],
  career: ['총 경력 긴 순', (a, b) => (b.employee.totalCareerMonths ?? -1) - (a.employee.totalCareerMonths ?? -1)],
}
const score = (value) => value === null ? '—' : value.toFixed(2)

function EmployeeDetail({ employee, user }) {
  const names = Object.fromEntries(employee.assignments.map((assignment) => [assignment.projectId, assignment.projectName]))
  // HR reads this report for pay decisions but cannot open project screens (executives only).
  const linkProjects = hasPermission(getUserPermissions(user), PERMISSIONS.PROJECT_VIEW)
  return <div className="incentive-detail">
    <div className="incentive-detail-head"><p>{employee.employmentStatus} · 총 경력 {employee.totalCareerText ?? '산정 불가 (퇴직일 정보 없음)'}</p>
      <Link className="button ghost compact" to={`/admin/history?employeeId=${employee.employeeId}`}>전체 투입 이력</Link></div>
    <h3 className="table-caption">기간에 걸친 투입</h3>
    <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>직무</th><th>투입 기간</th></tr></thead><tbody>
      {employee.assignments.map((assignment) => <tr key={assignment.assignmentId}><td>{linkProjects ? <Link to={`/projects/${assignment.projectId}`}>{assignment.projectName}</Link> : <strong>{assignment.projectName}</strong>}<br />{assignment.projectId}</td><td>{assignment.role}</td><td>{assignment.assignStartDate} ~ {assignment.assignEndDate}</td></tr>)}
    </tbody></table></div>
    <h3 className="table-caption">프로젝트별 평가 평균</h3>
    <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>유형</th><th>평가 수</th><th>업무 평균</th><th>소통 평균</th></tr></thead><tbody>
      {employee.evaluationAverages.map((average) => <tr key={`${average.projectId}:${average.evaluationType}`}>
        <td><Link to={`/evaluations/results${query({ employeeId: employee.employeeId, projectId: average.projectId })}`}>{names[average.projectId] ?? average.projectId}</Link><br />{average.projectId}</td>
        <td>{EVALUATION_TYPES[average.evaluationType]}</td><td>{average.evaluationCount}</td><td>{score(Number(average.workScoreAverage))} / 5</td><td>{score(Number(average.commScoreAverage))} / 5</td>
      </tr>)}
      {employee.evaluationAverages.length === 0 && <tr><td className="empty-cell" colSpan={5}>{employee.employeeId === user.employeeId ? '본인이 받은 평가와 평균은 조회할 수 없습니다.' : '집계할 평가가 없습니다.'}</td></tr>}
    </tbody></table></div>
  </div>
}

export default function IncentivePage({ user }) {
  const [params, setParams] = useSearchParams()
  const [error, setError] = useState('')
  const [picked, setPicked] = useState('')
  const [sort, setSort] = useState('id')
  const [opened, setOpened] = useState('')
  const from = params.get('from') || ''
  const to = params.get('to') || ''
  const invalid = periodError(from, to)
  const report = useResource(invalid ? null : `/history/incentive${query({ from, to })}`)
  const presets = incentivePresets(todaySeoul())
  function apply(next) {
    setError(''); setOpened(''); setPicked(''); setParams(next.from ? next : {})
    // Changed periods load automatically; only refresh explicitly when the period is unchanged.
    if ((next.from || '') === from && (next.to || '') === to) report.reload()
  }
  function submit(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const failure = periodError(values.from, values.to)
    setError(failure)
    if (!failure) apply(values)
  }
  const rows = report.data ? report.data.employees.map(incentiveSummary)
    .filter((row) => !picked || row.employee.employeeId === picked)
    .sort(SORTS[sort][1]) : []
  return <section className="content-page">
    <PageHeader eyebrow="INCENTIVE" title="인센티브 기초자료" description="정한 기간에 투입된 직원의 투입 이력, 총 경력과 평가 평균을 모읍니다. 지급액은 계산하지 않습니다." />
    {(error || invalid) && <p className="form-message error" role="alert">{error || invalid}</p>}
    <form className="panel filter-panel" onSubmit={submit} key={`${from}:${to}`}>
      <label>투입 기간 시작<input name="from" type="date" defaultValue={from} /></label>
      <label>투입 기간 끝<input name="to" type="date" defaultValue={to} /></label>
      <div className="table-actions"><button className="button primary">조회</button></div>
      <div className="preset-row"><span>빠른 선택</span>{presets.map(([label, range]) => <button key={label} type="button"
        className={`chip-button ${range.from === from && range.to === to ? 'selected' : ''}`} onClick={() => apply(range)}>{label}</button>)}</div>
    </form>
    <p className="help-text">지급 대상 기간(예: 올해 하반기)을 고르면 그 기간에 하루라도 투입된 직원과 해당 투입을 모읍니다. 평가 평균은 그 투입 프로젝트에서 받은 평가 전체로 계산하며(작성 날짜 무관), 본인이 받은 평가는 표시하지 않습니다. 두 날짜를 비우면 전체 이력입니다.</p>
    {!invalid && <RemoteState resource={report}>{report.data && <section className="panel table-panel">
      <div className="panel-heading"><div><h2>{report.data.from ? `${report.data.from} ~ ${report.data.to}` : '전체 기간'} · {report.data.employees.length}명</h2>
        <p>총 경력 산정일 {report.data.careerAsOfDate} · 평균은 평가 건수로 가중한 값</p></div>
        <button type="button" className="button ghost compact" disabled={!report.data.employees.length} onClick={() => downloadCsv(`인센티브기초자료_${report.data.from ? `${report.data.from}_${report.data.to}` : '전체기간'}.csv`, incentiveCsv(report.data))}>전체 CSV 다운로드</button></div>
      <div className="table-toolbar">
        <SearchSelect items={report.data.employees} value={picked} onChange={(key) => { setPicked(key); setOpened(key) }} emptyLabel="전체 직원"
          getKey={(employee) => employee.employeeId} getLabel={(employee) => employee.employeeName} getDetail={(employee) => employee.employmentStatus} placeholder="직원 이름 또는 번호 검색" />
        <select value={sort} onChange={(event) => setSort(event.target.value)} aria-label="정렬">{Object.entries(SORTS).map(([key, [label]]) => <option key={key} value={key}>{label}</option>)}</select>
        {picked && <span className="muted-note">{rows.length}명 표시</span>}
      </div>
      <div className="table-scroll"><table className="incentive-table"><thead><tr><th>직원</th><th>재직</th><th>총 경력</th><th>참여 프로젝트</th><th>평가 수</th><th>업무 평균</th><th>소통 평균</th><th></th></tr></thead><tbody>
        {rows.map((row) => { const e = row.employee; const open = opened === e.employeeId
          return <Fragment key={e.employeeId}>
            <tr className={open ? 'expanded' : ''} onClick={() => setOpened(open ? '' : e.employeeId)}>
              <td><strong>{e.employeeName}</strong><br />{e.employeeId}</td><td>{e.employmentStatus}</td><td>{e.totalCareerText ?? '—'}</td>
              <td>{row.projectCount}개 <span className="muted-note">(투입 {e.assignments.length}건)</span></td><td>{row.evaluationCount}</td>
              <td>{score(row.workAverage)}</td><td>{score(row.commAverage)}</td>
              <td><button type="button" className="button ghost compact" aria-expanded={open}>{open ? '접기' : '상세'}</button></td>
            </tr>
            {open && <tr className="detail-row"><td colSpan={8}><EmployeeDetail employee={e} user={user} /></td></tr>}
          </Fragment> })}
        {rows.length === 0 && <tr><td colSpan={8} className="empty-cell">{report.data.employees.length ? '검색 조건에 맞는 직원이 없습니다.' : '해당 기간에 투입된 직원이 없습니다.'}</td></tr>}
      </tbody></table></div>
    </section>}</RemoteState>}
  </section>
}
