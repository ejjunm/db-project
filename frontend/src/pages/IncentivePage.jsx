import { useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import { query } from '../services/api'
import { EVALUATION_TYPES } from '../services/domain'
import { downloadCsv, incentiveCsv, periodError } from '../services/reporting'

export default function IncentivePage({ user }) {
  const [params, setParams] = useSearchParams()
  const [error, setError] = useState('')
  const from = params.get('from') || ''
  const to = params.get('to') || ''
  const invalid = periodError(from, to)
  const report = useResource(invalid ? null : `/history/incentive${query({ from, to })}`)
  function submit(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const failure = periodError(values.from, values.to)
    setError(failure)
    if (!failure) {
      setParams(values.from ? values : {})
      if (values.from === from && values.to === to) report.reload()
    }
  }
  return <section className="content-page">
    <PageHeader eyebrow="INCENTIVE" title="인센티브 기초자료" description="직원별 투입 이력, 총 경력과 평가 평균을 확인합니다. 지급액은 계산하지 않습니다." />
    {(error || invalid) && <p className="form-message error" role="alert">{error || invalid}</p>}
    <form className="panel filter-panel" onSubmit={submit} key={`${from}:${to}`}>
      <label>조회 시작일<input name="from" type="date" defaultValue={from} /></label>
      <label>조회 종료일<input name="to" type="date" defaultValue={to} /></label>
      <div className="table-actions"><button className="button primary">조회</button><button className="button ghost" type="button" onClick={(event) => { event.currentTarget.form.reset(); setError(''); setParams({}); if (!from && !to) report.reload() }}>전체 기간</button></div>
    </form>
    <p className="help-text">두 날짜를 모두 비우면 전체 이력을 조회합니다. 기간과 겹치는 투입을 선택하며, 해당 프로젝트의 평가는 작성 날짜와 관계없이 집계합니다. 본인이 받은 평가는 표시하지 않습니다.</p>
    {!invalid && <RemoteState resource={report}>{report.data && <>
      <div className="table-actions"><p className="report-summary">{report.data.from ? `${report.data.from} ~ ${report.data.to}` : '전체 기간'} · {report.data.employees.length}명 · 총 경력 산정일: {report.data.careerAsOfDate}</p>
        <button type="button" className="button ghost compact" disabled={!report.data.employees.length} onClick={() => downloadCsv(`인센티브기초자료_${report.data.from ? `${report.data.from}_${report.data.to}` : '전체기간'}.csv`, incentiveCsv(report.data))}>CSV 다운로드</button></div>
      {report.data.employees.length === 0 && <p className="panel empty-state">해당 기간에 투입된 직원이 없습니다.</p>}
      {report.data.employees.map((employee) => <section key={employee.employeeId} className="panel report-card">
        <div className="panel-heading"><div><h2>{employee.employeeName} · {employee.employeeId}</h2><p>{employee.employmentStatus} · 총 경력: {employee.totalCareerText ?? '산정 불가 (퇴직일 정보 없음)'}</p></div>
          <Link className="button ghost compact" to={`/admin/history?employeeId=${employee.employeeId}`}>전체 투입 이력</Link></div>
        <h3 className="table-caption">기간에 해당하는 투입</h3>
        <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>직무</th><th>저장된 투입 기간</th></tr></thead><tbody>
          {employee.assignments.map((assignment) => <tr key={assignment.assignmentId}><td><Link to={`/projects/${assignment.projectId}`}>{assignment.projectName}</Link><br />{assignment.projectId}</td><td>{assignment.role}</td><td>{assignment.assignStartDate} ~ {assignment.assignEndDate}</td></tr>)}
        </tbody></table></div>
        <h3 className="table-caption">프로젝트별 평가 평균</h3>
        <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>유형</th><th>평가 수</th><th>업무 평균</th><th>소통 평균</th></tr></thead><tbody>
          {employee.evaluationAverages.map((average) => <tr key={`${average.projectId}:${average.evaluationType}`}>
            <td><Link to={`/evaluations/results${query({ employeeId: employee.employeeId, projectId: average.projectId })}`}>{average.projectId}</Link></td>
            <td>{EVALUATION_TYPES[average.evaluationType]}</td><td>{average.evaluationCount}</td><td>{average.workScoreAverage} / 5</td><td>{average.commScoreAverage} / 5</td>
          </tr>)}
          {employee.evaluationAverages.length === 0 && <tr><td className="empty-cell" colSpan={5}>{employee.employeeId === user.employeeId ? '본인이 받은 평가와 평균은 조회할 수 없습니다.' : '집계할 평가가 없습니다.'}</td></tr>}
        </tbody></table></div>
      </section>)}
    </>}</RemoteState>}
  </section>
}
