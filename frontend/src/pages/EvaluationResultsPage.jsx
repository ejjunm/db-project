import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import EvaluationTable from '../components/EvaluationTable'
import { query } from '../services/api'
import { EVALUATION_TYPES } from '../services/domain'
import { evaluationResultError } from '../services/evaluations'
import { downloadCsv, evaluationCsv } from '../services/reporting'

export default function EvaluationResultsPage({ user }) {
  const [params, setParams] = useSearchParams()
  const filters = { employeeId: params.get('employeeId') || '', projectId: params.get('projectId') || '', type: params.get('type') || '' }
  const invalid = evaluationResultError(filters)
  const employees = useResource('/employees')
  const projects = useResource('/projects')
  const results = useResource(invalid ? null : `/evaluations${query(filters)}`)
  function search(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    setParams(Object.fromEntries(Object.entries(values).filter(([, value]) => value !== '')))
    // Changed filters load automatically; only refresh explicitly when the query is unchanged.
    if (query(values) === query(filters)) results.reload()
  }
  return <section className="content-page">
    <PageHeader eyebrow="EVALUATION REPORT" title="평가 결과" description="직원 또는 프로젝트별 평가 내역과 유형별 평균을 확인합니다. 인사고과의 근거 자료로 활용됩니다." actions={<Link className="button ghost" to={`/evaluations/new${query({ projectId: filters.projectId })}`}>평가 작성</Link>} />
    <RemoteState resource={employees}><RemoteState resource={projects}>
      <form className="panel filter-panel" onSubmit={search} key={params.toString()}>
        <label>직원<select name="employeeId" defaultValue={filters.employeeId}><option value="">전체 직원</option>{employees.data?.map((employee) => <option key={employee.employeeId} value={employee.employeeId} disabled={employee.employeeId === user.employeeId}>{employee.employeeName} · {employee.employeeId}{employee.employeeId === user.employeeId ? ' (본인 결과 제외)' : ''}</option>)}</select></label>
        <label>프로젝트<select name="projectId" defaultValue={filters.projectId}><option value="">전체 프로젝트</option>{projects.data?.projects.map((project) => <option key={project.projectId} value={project.projectId}>{project.projectName} · {project.projectId}</option>)}</select></label>
        <label>평가 유형<select name="type" defaultValue={filters.type}><option value="">전체 유형</option>{Object.entries(EVALUATION_TYPES).map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>
        <div className="table-actions"><button className="button primary">조회</button><button className="button ghost" type="button" onClick={(event) => { event.currentTarget.form.reset(); setParams({}) }}>초기화</button></div>
      </form>
    </RemoteState></RemoteState>
    <p className="help-text">직원과 프로젝트를 모두 선택하면 두 조건에 해당하는 평가만 조회합니다. 본인이 받은 평가는 내역과 평균에서 제외됩니다.</p>
    {invalid ? <p className="form-message" role="status">{invalid}</p> : <RemoteState resource={results}>{results.data && <>
      <div className="panel table-panel"><div className="panel-heading"><h2>유형별 평균</h2>
        <button type="button" className="button ghost compact" disabled={!results.data.evaluations.length} onClick={() => downloadCsv(`평가결과_${[filters.employeeId, filters.projectId, filters.type].filter(Boolean).join('_')}.csv`, evaluationCsv(results.data.evaluations))}>평가 내역 CSV</button></div><div className="table-scroll"><table>
        <thead><tr><th>평가 유형</th><th>평가 수</th><th>업무 수행 평균</th><th>의사소통 평균</th></tr></thead><tbody>
          {results.data.averages.map((average) => <tr key={average.evaluationType}><td>{EVALUATION_TYPES[average.evaluationType]}</td><td>{average.evaluationCount}</td><td>{Number(average.workScoreAverage).toFixed(2)} / 5</td><td>{Number(average.commScoreAverage).toFixed(2)} / 5</td></tr>)}
          {results.data.averages.length === 0 && <tr><td colSpan={4} className="empty-cell">집계할 평가가 없습니다.</td></tr>}
        </tbody></table></div></div>
      <EvaluationTable evaluations={results.data.evaluations} />
    </>}</RemoteState>}
  </section>
}
