import { useState } from 'react'
import { Link, useNavigate } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import { api } from '../services/api'
import { projectError } from '../services/domain'

export default function ProjectCreatePage() {
  const customers = useResource('/customers')
  const navigate = useNavigate()
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  async function submit(event) {
    event.preventDefault()
    if (busy) return
    const data = Object.fromEntries(new FormData(event.currentTarget))
    const body = { ...data, projectName: data.projectName.trim(), customerId: Number(data.customerId) }
    const invalid = projectError(body)
    if (invalid) { setError(invalid); return }
    setBusy(true); setError('')
    try {
      const created = await api('/projects', { method: 'POST', body })
      navigate(`/projects/${created.projectId}`, { replace: true, state: { created: true } })
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  return <section className="content-page narrow-page"><div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link> / 등록</div><h1>프로젝트 등록</h1>
    <RemoteState resource={customers}><form className="panel form-panel" onSubmit={submit}>
      {error && <p className="form-message error" role="alert">{error}</p>}
      <fieldset disabled={busy || !customers.data?.length}>
        <label className="field">프로젝트명<input name="projectName" required maxLength={100} /></label>
        <label className="field">고객사<select name="customerId" defaultValue="" required><option value="" disabled>고객사를 선택해 주세요</option>{customers.data?.map((c) => <option key={c.customerId} value={c.customerId}>{c.customerName}</option>)}</select></label>
        <div className="form-grid"><label className="field">시작일<input name="startDate" type="date" required /></label><label className="field">종료일<input name="endDate" type="date" required /></label></div>
        <p className="form-note">프로젝트 번호는 등록 완료 시 자동으로 부여됩니다.</p><button className="button primary">{busy ? '등록 중…' : '등록'}</button>
      </fieldset>
      {customers.data?.length === 0 && <p role="status">등록된 고객사가 없습니다. 담당자에게 고객사 등록을 요청해 주세요.</p>}
    </form></RemoteState>
  </section>
}
