import { useState } from 'react'
import { useSearchParams } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import HistoryTable from '../components/HistoryTable'
import PageHeader from '../components/PageHeader'
import { query } from '../services/api'
import { todaySeoul } from '../services/domain'
import { historyDateError } from '../services/reporting'

export default function HistoryManagementPage() {
  const [params, setParams] = useSearchParams()
  const [error, setError] = useState('')
  const mode = params.get('mode') === 'date' ? 'date' : 'employee'
  const employeeId = params.get('employeeId') || ''
  const date = params.get('date') || todaySeoul()
  const employees = useResource(mode === 'employee' ? '/employees' : null)
  const invalid = mode === 'date' ? historyDateError(date, todaySeoul())
    : employeeId && !/^\d{8}$/.test(employeeId) ? '직원번호는 8자리 숫자입니다.' : ''
  const path = invalid ? null : mode === 'date' ? `/history/assignments${query({ date })}`
    : employeeId ? `/history/employees/${employeeId}` : null
  const history = useResource(path)

  function submit(event) {
    event.preventDefault()
    const value = Object.fromEntries(new FormData(event.currentTarget))
    const failure = mode === 'date' ? historyDateError(value.date, todaySeoul()) : ''
    setError(failure)
    if (!failure) {
      setParams({ mode, ...value })
      if (mode === 'date' ? value.date === date : value.employeeId === employeeId) history.reload()
    }
  }
  function changeMode(next) { setError(''); setParams(next === 'date' ? { mode: next, date: todaySeoul() } : {}) }

  return <section className="content-page">
    <PageHeader eyebrow="ASSIGNMENT HISTORY" title="투입 이력 조회" description="직원별 전체 투입 이력이나, 특정 날짜에 누가 어느 프로젝트에 어떤 직무로 투입돼 있었는지 조회합니다." />
    <div className="tabs" role="tablist" aria-label="이력 조회 방식">
      <button type="button" role="tab" aria-selected={mode === 'employee'} className={mode === 'employee' ? 'active' : ''} onClick={() => changeMode('employee')}>직원별 조회</button>
      <button type="button" role="tab" aria-selected={mode === 'date'} className={mode === 'date' ? 'active' : ''} onClick={() => changeMode('date')}>특정 날짜 조회</button>
    </div>
    {(error || invalid) && <p className="form-message error" role="alert">{error || invalid}</p>}
    {mode === 'employee' ? <RemoteState resource={employees}>
      <form className="panel filter-panel" onSubmit={submit} key={`employee:${employeeId}`}>
        <label>직원<select name="employeeId" defaultValue={employeeId} required><option value="">직원을 선택해 주세요</option>
          {employees.data?.map((employee) => <option key={employee.employeeId} value={employee.employeeId}>{employee.employeeName} · {employee.employeeId} · {employee.employmentStatus}</option>)}
        </select></label><button className="button primary">조회</button>
        <p className="help-text">퇴직 직원의 이력도 조회할 수 있습니다.</p>
      </form>
    </RemoteState> : <form className="panel filter-panel" onSubmit={submit} key={`date:${date}`}>
      <label>조회 날짜<input name="date" type="date" defaultValue={date} max={todaySeoul()} required /></label><button className="button primary">조회</button>
      <p className="help-text">선택한 날짜에 투입 중인 직원입니다. 시작일과 종료일 당일을 포함합니다.</p>
    </form>}
    {path ? <RemoteState resource={history}>{history.data && <section className="panel table-panel">
      <div className="panel-heading"><h2>{mode === 'date' ? `${date} 기준` : `${employeeId} 전체 이력`} · {history.data.length}건</h2></div>
      <HistoryTable rows={history.data} />
    </section>}</RemoteState> : !invalid && <p className="panel empty-state">직원을 선택한 뒤 조회해 주세요.</p>}
  </section>
}
