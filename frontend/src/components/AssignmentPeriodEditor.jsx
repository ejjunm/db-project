import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from './RemoteState'
import { assignmentPeriodError } from '../services/projectActions'

export default function AssignmentPeriodEditor({ assignment, project, data, busy, onSave, onClose }) {
  // Historical assignments may belong to retired employees, absent from the creation selector.
  const employee = useResource(`/employees/${assignment.employeeId}`)
  const [error, setError] = useState('')
  const started = assignment.assignStartDate <= data.baseDate
  function submit(event) {
    event.preventDefault()
    const body = Object.fromEntries(new FormData(event.currentTarget))
    const invalid = assignmentPeriodError(body, assignment, project, employee.data, data.baseDate, data.assignments)
    setError(invalid)
    if (!invalid) onSave(body)
  }
  return <section className="panel form-panel"><h2>투입 기간 수정 · {assignment.employeeName}</h2><p>{assignment.role} · {assignment.employeeId}</p>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <RemoteState resource={employee}>{employee.data && <form onSubmit={submit}><fieldset disabled={busy}>
      <div className="form-grid">
        <label className="field">투입 시작일<input name="assignStartDate" type="date" defaultValue={assignment.assignStartDate} readOnly={started} min={employee.data.hireDate > project.startDate ? employee.data.hireDate : project.startDate} max={project.actualEndDate} required /></label>
        <label className="field">투입 종료일<input name="assignEndDate" type="date" defaultValue={assignment.assignEndDate} min={project.startDate} max={project.actualEndDate} required /></label>
      </div>
      {started && <p className="help-text">이미 시작된 투입은 종료일만 수정할 수 있습니다.</p>}
      <div className="form-actions"><button type="button" className="button ghost" onClick={onClose}>닫기</button><button className="button primary">기간 저장</button></div>
    </fieldset></form>}</RemoteState>
  </section>
}
