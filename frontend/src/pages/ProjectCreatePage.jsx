import { useState } from 'react'
import { Link, useNavigate } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import SearchSelect from '../components/SearchSelect'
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
    if (!data.customerId) { setError('고객사를 선택해 주세요.'); return }
    const body = { ...data, projectName: data.projectName.trim(), customerId: Number(data.customerId) }
    const invalid = projectError(body)
    if (invalid) { setError(invalid); return }
    setBusy(true); setError('')
    try {
      const created = await api('/projects', { method: 'POST', body })
      navigate(`/projects/${created.projectId}`, { replace: true, state: { created: true } })
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  return <section className="content-page narrow-page">
    <PageHeader breadcrumb={<><Link to="/projects">프로젝트 관리</Link><span>/</span><span>새 프로젝트</span></>} eyebrow="NEW PROJECT" title="프로젝트 등록" description="프로젝트명, 발주처(고객사), 착수일과 종료일을 입력합니다. 투입 인력은 등록 후 배정합니다." />
    <RemoteState resource={customers}><form className="panel form-panel" onSubmit={submit}>
      {error && <p className="form-message error" role="alert">{error}</p>}
      <fieldset disabled={busy || !customers.data?.length}>
        <label className="field">프로젝트명<input name="projectName" required maxLength={100} /></label>
        <label className="field">고객사{customers.data && <SearchSelect items={customers.data} getKey={(c) => String(c.customerId)} getLabel={(c) => c.customerName} placeholder="고객사 이름 또는 번호로 검색" name="customerId" />}</label>
        <div className="form-grid"><label className="field">착수일<input name="startDate" type="date" required /></label><label className="field">종료일<input name="endDate" type="date" required /></label></div>
        <p className="form-note">프로젝트 번호(P + 연도 + 순번)는 등록할 때 자동으로 부여됩니다.</p><div className="form-actions"><Link className="button ghost" to="/projects">취소</Link><button className="button primary">{busy ? '등록 중…' : '프로젝트 등록'}</button></div>
      </fieldset>
      {customers.data?.length === 0 && <p role="status">등록된 고객사가 없습니다. 담당자에게 고객사 등록을 요청해 주세요.</p>}
    </form></RemoteState>
  </section>
}
