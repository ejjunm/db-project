import { useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import EvaluationTable from '../components/EvaluationTable'
import HistoryTable from '../components/HistoryTable'
import SearchSelect from '../components/SearchSelect'
import { api, query } from '../services/api'
import { EVALUATION_TYPES } from '../services/domain'
import { evaluationResultError } from '../services/evaluations'
import { hasPermission, PERMISSIONS } from '../services/permissions'
import { downloadCsv, evaluationCsv, projectCounts } from '../services/reporting'

// Only developers are ever assigned (DAR-008), so other job groups never have evaluations to show.
// Evaluations exist only for projects the evaluatee took part in, so once an employee is picked
// the project choices shrink to that employee's projects (from their assignment history).
function ResultFilters({ filters, employees, counts, projects, user, onSearch, onReset }) {
  const [employeeId, setEmployeeId] = useState(filters.employeeId)
  const [projectId, setProjectId] = useState(filters.projectId)
  const history = useResource(employeeId ? `/history/employees/${employeeId}` : null)
  const choices = employeeId
    ? [...new Map((history.data || []).map((row) => [row.projectId, { projectId: row.projectId, projectName: row.projectName }])).values()]
    : projects
  function pickEmployee(next) {
    setEmployeeId(next)
    if (next) setProjectId('')
  }
  return <form className="panel filter-panel" onSubmit={onSearch}>
    <label>직원<SearchSelect name="employeeId" items={employees} value={employeeId} onChange={pickEmployee} emptyLabel="전체 직원"
      getKey={(employee) => employee.employeeId} getLabel={(employee) => employee.employeeName}
      getDetail={(employee) => [counts ? `참여 ${counts[employee.employeeId] ?? 0}건` : null, employee.employeeId === user.employeeId ? '본인 결과 제외' : employee.employmentStatus].filter(Boolean).join(' · ')}
      isDisabled={(employee) => employee.employeeId === user.employeeId} /></label>
    <label>프로젝트{employeeId && history.loading ? <input disabled placeholder="참여 프로젝트 불러오는 중…" />
      : <SearchSelect key={employeeId} name="projectId" items={choices} value={projectId} onChange={setProjectId}
        emptyLabel={employeeId ? `참여 프로젝트 전체 (${choices.length}개)` : '전체 프로젝트'} placeholder="프로젝트명 또는 번호로 검색"
        noMatch={employeeId ? '이 직원이 참여한 프로젝트 중 일치하는 것이 없습니다.' : '검색 결과가 없습니다.'}
        getKey={(project) => project.projectId} getLabel={(project) => project.projectName} />}</label>
    <label>평가 유형<select name="type" defaultValue={filters.type}><option value="">전체 유형</option>{Object.entries(EVALUATION_TYPES).map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>
    <div className="table-actions"><button className="button primary">조회</button><button className="button ghost" type="button" onClick={() => { setEmployeeId(''); setProjectId(''); onReset() }}>초기화</button></div>
  </form>
}

export default function EvaluationResultsPage({ user, permissions }) {
  const [params, setParams] = useSearchParams()
  const filters = { employeeId: params.get('employeeId') || '', projectId: params.get('projectId') || '', type: params.get('type') || '' }
  const invalid = evaluationResultError(filters)
  const employees = useResource('/employees')
  const projects = useResource('/projects')
  // Whole-period participation, as on the assignment history screen: labels the picker and puts active people first.
  const totals = useResource('/history/incentive')
  const counts = totals.data ? projectCounts(totals.data) : null
  const developers = employees.data && employees.data.filter((employee) => employee.jobGroup === '개발')
    .sort((a, b) => (counts ? (counts[b.employeeId] ?? 0) - (counts[a.employeeId] ?? 0) : 0) || a.employeeName.localeCompare(b.employeeName, 'ko'))
  const participation = useResource(filters.employeeId && !invalid ? `/history/employees/${filters.employeeId}` : null)
  const selected = employees.data?.find((employee) => employee.employeeId === filters.employeeId)
  const results = useResource(invalid ? null : `/evaluations${query(filters)}`)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  function search(event) {
    event.preventDefault()
    setError(''); setNotice('')
    const values = Object.fromEntries(new FormData(event.currentTarget))
    setParams(Object.fromEntries(Object.entries(values).filter(([, value]) => value !== '')))
    // Changed filters load automatically; only refresh explicitly when the query is unchanged.
    if (query(values) === query(filters)) results.reload()
  }
  async function remove(row) {
    if (busy || !window.confirm(`${row.evaluateeEmployeeName}님이 ${row.projectName}에서 받은 ${EVALUATION_TYPES[row.evaluationType]}(${row.evaluationDate})를 삭제하시겠습니까? 삭제한 평가는 내역과 평균에서 빠지며 되돌릴 수 없습니다.`)) return
    setBusy(true); setError(''); setNotice('')
    try { await api(`/evaluations/${row.evaluationId}`, { method: 'DELETE' }); setNotice('평가를 삭제했습니다.') }
    catch (failure) { setError(failure.message) }
    finally { setBusy(false); results.reload() }
  }
  return <section className="content-page">
    <PageHeader eyebrow="EVALUATION REPORT" title="평가 결과" description="직원 또는 프로젝트별 평가 내역과 유형별 평균을 확인합니다. 인사고과의 근거 자료로 활용됩니다." actions={<Link className="button ghost" to={`/evaluations/new${query({ projectId: filters.projectId })}`}>평가 작성</Link>} />
    <RemoteState resource={employees}><RemoteState resource={projects}>
      {employees.data && projects.data && <ResultFilters key={`${params.toString()}:${Boolean(counts)}`} filters={filters} employees={developers} counts={counts} projects={projects.data.projects} user={user}
        onSearch={search} onReset={() => { setError(''); setNotice(''); setParams({}) }} />}
    </RemoteState></RemoteState>
    <p className="help-text">프로젝트에 투입되는 개발 직군 직원만 고를 수 있으며(퇴직자 포함, 참여 프로젝트가 많은 직원부터), 직원을 고르면 그 직원이 참여한 프로젝트만 선택할 수 있습니다. 직원과 프로젝트를 모두 선택하면 두 조건에 해당하는 평가만 조회합니다. 본인이 받은 평가는 내역과 평균에서 제외됩니다. {hasPermission(permissions, PERMISSIONS.EVALUATION_DELETE) ? '잘못 등록된 평가는 내역의 삭제 버튼으로 지울 수 있습니다.' : '잘못 등록된 평가의 삭제는 경영진에게 요청해 주세요.'}</p>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    {invalid ? <p className="form-message" role="status">{invalid}</p> : <RemoteState resource={results}>{results.data && <>
      <div className="panel table-panel"><div className="panel-heading"><h2>유형별 평균</h2>
        <button type="button" className="button ghost compact" disabled={!results.data.evaluations.length} onClick={() => downloadCsv(`평가결과_${[filters.employeeId, filters.projectId, filters.type].filter(Boolean).join('_')}.csv`, evaluationCsv(results.data.evaluations))}>평가 내역 CSV</button></div><div className="table-scroll"><table>
        <thead><tr><th>평가 유형</th><th>평가 수</th><th>업무 수행 평균</th><th>의사소통 평균</th></tr></thead><tbody>
          {results.data.averages.map((average) => <tr key={average.evaluationType}><td>{EVALUATION_TYPES[average.evaluationType]}</td><td>{average.evaluationCount}</td><td>{Number(average.workScoreAverage).toFixed(2)} / 5</td><td>{Number(average.commScoreAverage).toFixed(2)} / 5</td></tr>)}
          {results.data.averages.length === 0 && <tr><td colSpan={4} className="empty-cell">집계할 평가가 없습니다.</td></tr>}
        </tbody></table></div></div>
      <EvaluationTable evaluations={results.data.evaluations} onDelete={hasPermission(permissions, PERMISSIONS.EVALUATION_DELETE) ? remove : undefined} busy={busy} />
    </>}</RemoteState>}
    {filters.employeeId && !invalid && <RemoteState resource={participation}>{participation.data && <section className="panel table-panel">
      <div className="panel-heading"><div><h2>{selected?.employeeName ?? filters.employeeId} 참여 이력 · {participation.data.length}건</h2><p>평가를 받은 프로젝트와 투입 기간을 함께 확인합니다.</p></div>
        <Link className="button ghost compact" to={`/admin/history${query({ employeeId: filters.employeeId })}`}>투입 이력 조회</Link></div>
      <HistoryTable rows={participation.data} showEmployee={false} linkProjects={hasPermission(permissions, PERMISSIONS.PROJECT_VIEW)} />
    </section>}</RemoteState>}
  </section>
}
