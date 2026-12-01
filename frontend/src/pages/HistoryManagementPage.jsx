import { useState } from 'react'
import { useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import HistoryTable from '../components/HistoryTable'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
import { query } from '../services/api'
import { todaySeoul } from '../services/domain'
import { hasPermission, PERMISSIONS } from '../services/permissions'
import { historyDateError } from '../services/reporting'

export default function HistoryManagementPage({ permissions }) {
  const [params, setParams] = useSearchParams()
  const [error, setError] = useState('')
  // Staffing on a given date is an operations view for executives; HR uses the per-employee history (career records).
  const byDate = hasPermission(permissions, PERMISSIONS.HISTORY_BY_DATE)
  const mode = byDate && params.get('mode') === 'date' ? 'date' : 'employee'
  const employeeId = params.get('employeeId') || ''
  const date = params.get('date') || todaySeoul()
  const employees = useResource(mode === 'employee' ? '/employees' : null)
  // Whole-period incentive data has every employee's assignments; used only to order the picker.
  const totals = useResource(mode === 'employee' ? '/history/incentive' : null)
  const projectCounts = Object.fromEntries((totals.data?.employees || []).map((e) => [e.employeeId, new Set(e.assignments.map((a) => a.projectId)).size]))
  const count = (employee) => projectCounts[employee.employeeId] ?? 0
  const ordered = employees.data && [...employees.data].sort((a, b) => count(b) - count(a) || a.employeeName.localeCompare(b.employeeName, 'ko'))
  const invalid = mode === 'date' ? historyDateError(date, todaySeoul())
    : employeeId && !/^\d{8}$/.test(employeeId) ? '직원번호는 8자리 숫자입니다.' : ''
  const path = invalid ? null : mode === 'date' ? `/history/assignments${query({ date })}`
    : employeeId ? `/history/employees/${employeeId}` : null
  const history = useResource(path)

  // Only the date tab submits a form; the employee tab loads as soon as an employee is picked.
  function submit(event) {
    event.preventDefault()
    const value = Object.fromEntries(new FormData(event.currentTarget))
    const failure = historyDateError(value.date, todaySeoul())
    setError(failure)
    if (!failure) {
      setParams({ mode, ...value })
      if (value.date === date) history.reload()
    }
  }
  function pickEmployee(next) {
    setError(''); setParams(next ? { employeeId: next } : {})
    if (next && next === employeeId) history.reload()
  }
  function changeMode(next) { setError(''); setParams(next === 'date' ? { mode: next, date: todaySeoul() } : {}) }

  return <section className="content-page">
    <PageHeader eyebrow="ASSIGNMENT HISTORY" title="투입 이력 조회" description="직원별 전체 투입 이력이나, 특정 날짜에 누가 어느 프로젝트에 어떤 직무로 투입돼 있었는지 조회합니다." />
    <div className="tabs" role="tablist" aria-label="이력 조회 방식">
      <button type="button" role="tab" aria-selected={mode === 'employee'} className={mode === 'employee' ? 'active' : ''} onClick={() => changeMode('employee')}>직원별 조회</button>
      {byDate && <button type="button" role="tab" aria-selected={mode === 'date'} className={mode === 'date' ? 'active' : ''} onClick={() => changeMode('date')}>특정 날짜 조회</button>}
    </div>
    {(error || invalid) && <p className="form-message error" role="alert">{error || invalid}</p>}
    {mode === 'employee' ? <RemoteState resource={employees}>
      <div className="panel filter-panel" key={`employee:${employeeId}`}>
        <label>직원{ordered && <SearchSelect items={ordered} value={employeeId} onChange={pickEmployee}
          getKey={(employee) => employee.employeeId} getLabel={(employee) => employee.employeeName}
          getDetail={(employee) => `${totals.data ? `참여 ${count(employee)}건 · ` : ''}${employee.jobGroup} · ${employee.employmentStatus}`} />}</label>
        <p className="help-text">참여 프로젝트가 많은 직원부터 보입니다. 이름이나 직원번호를 입력해 고르면 바로 조회합니다. 퇴직 직원의 이력도 조회할 수 있습니다.</p>
      </div>
    </RemoteState> : <form className="panel filter-panel" onSubmit={submit} key={`date:${date}`}>
      <label>조회 날짜<input name="date" type="date" defaultValue={date} max={todaySeoul()} required /></label><button className="button primary">조회</button>
      <p className="help-text">선택한 날짜에 투입 중인 직원입니다. 시작일과 종료일 당일을 포함합니다.</p>
    </form>}
    {path ? <RemoteState resource={history}>{history.data && <section className="panel table-panel">
      <div className="panel-heading"><h2>{mode === 'date' ? `${date} 기준` : `${employees.data?.find((employee) => employee.employeeId === employeeId)?.employeeName ?? employeeId} 전체 이력`} · {history.data.length}건</h2></div>
      <HistoryTable rows={history.data} showEmployee={mode === 'date'} linkProjects={hasPermission(permissions, PERMISSIONS.PROJECT_VIEW)} />
    </section>}</RemoteState> : !invalid && <p className="panel empty-state">조회할 직원을 선택해 주세요.</p>}
  </section>
}
