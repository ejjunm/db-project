import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import { api } from '../services/api'

function ContactEditor({ contact, busy, onSave, onClose }) {
  const [error, setError] = useState('')
  function submit(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    const contactName = values.contactName.trim()
    if (!contactName) { setError('담당자명을 입력해 주세요.'); return }
    setError('')
    onSave({ contactName, contactInfo: values.contactInfo.trim() || null }, event.currentTarget)
  }
  return <form className="panel form-panel" onSubmit={submit}>
    <h2>{contact ? `${contact.contactName} 담당자 수정` : '담당자 등록'}</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <fieldset disabled={busy}>
      <div className="form-grid"><label className="field">담당자명<input name="contactName" defaultValue={contact?.contactName || ''} maxLength={50} required /></label>
      <label className="field">연락처<input name="contactInfo" defaultValue={contact?.contactInfo || ''} maxLength={100} placeholder="이메일 또는 전화번호 (선택)" /></label></div>
      <div className="form-actions">{onClose && <button className="button ghost" type="button" onClick={onClose}>닫기</button>}<button className="button primary">{contact ? '담당자 변경 저장' : '담당자 등록'}</button></div>
    </fieldset>
  </form>
}

function CustomerDetails({ customer, onCustomerSaved }) {
  const contacts = useResource(`/customers/${customer.customerId}/contacts`)
  const [editing, setEditing] = useState(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  async function rename(event) {
    event.preventDefault()
    if (busy) return
    const customerName = new FormData(event.currentTarget).get('customerName').trim()
    if (!customerName) { setError('고객사명을 입력해 주세요.'); return }
    setBusy(true); setError(''); setNotice('')
    try {
      await api(`/customers/${customer.customerId}`, { method: 'PUT', body: { customerName } })
      onCustomerSaved(customerName)
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  async function saveContact(body, form) {
    if (busy) return
    setBusy(true); setError(''); setNotice('')
    try {
      await api(editing ? `/contacts/${editing.contactId}` : `/customers/${customer.customerId}/contacts`, { method: editing ? 'PUT' : 'POST', body })
      form.reset(); setEditing(null); contacts.reload(); setNotice('담당자 정보를 저장했습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  return <div className="stack">
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <section className="panel"><div className="panel-heading"><div><h2>{customer.customerName}</h2><p>고객사 번호 {customer.customerId}</p></div></div>
      <form className="inline-form" onSubmit={rename}><fieldset disabled={busy}>
        <label className="field">고객사명<input name="customerName" defaultValue={customer.customerName} maxLength={100} required /></label><button className="button ghost">이름 변경</button>
      </fieldset></form>
    </section>
    <RemoteState resource={contacts}>
      <div className="panel table-panel"><div className="panel-heading"><div><h2>담당자 · {contacts.data?.length ?? 0}명</h2><p>고객평가는 프로젝트 PM이 이 담당자의 평가를 대신 입력합니다.</p></div></div><div className="table-scroll"><table><thead><tr><th>담당자명</th><th>연락처</th><th>관리</th></tr></thead><tbody>
        {contacts.data?.map((contact) => <tr key={contact.contactId} className={editing?.contactId === contact.contactId ? 'editing' : ''}><td><strong>{contact.contactName}</strong></td><td className="wrap-cell">{contact.contactInfo || '—'}</td><td><button className="button ghost compact" disabled={busy} onClick={() => { setError(''); setNotice(''); setEditing(contact) }}>수정</button></td></tr>)}
        {contacts.data?.length === 0 && <tr><td colSpan={3} className="empty-cell">등록된 담당자가 없습니다.</td></tr>}
      </tbody></table></div></div>
    </RemoteState>
    <ContactEditor key={editing?.contactId || 'new'} contact={editing} busy={busy} onSave={saveContact} onClose={editing ? () => setEditing(null) : undefined} />
  </div>
}

export default function CustomersPage() {
  const customers = useResource('/customers')
  const [selectedId, setSelectedId] = useState(null)
  const [filter, setFilter] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const selected = customers.data?.find((item) => item.customerId === selectedId)
  async function create(event) {
    event.preventDefault()
    if (busy) return
    const form = event.currentTarget
    const customerName = new FormData(form).get('customerName').trim()
    if (!customerName) { setError('고객사명을 입력해 주세요.'); return }
    setBusy(true); setError(''); setNotice('')
    try {
      const result = await api('/customers', { method: 'POST', body: { customerName } })
      form.reset(); setSelectedId(result.customerId); setFilter(''); customers.reload(); setNotice('고객사를 등록했습니다. 담당자도 등록할 수 있습니다.')
    } catch (failure) { setError(failure.message) } finally { setBusy(false) }
  }
  const visible = customers.data?.filter((c) => c.customerName.toLowerCase().includes(filter.trim().toLowerCase())) || []
  return <section className="content-page">
    <PageHeader eyebrow="CUSTOMERS" title="고객사·담당자" description="프로젝트 발주처와, 고객평가를 맡는 고객사 담당자를 관리합니다." />
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <RemoteState resource={customers}><div className="permission-layout">
      <section className="panel list-panel">
        <div className="list-panel-head"><h2>고객사</h2><span>{customers.data?.length ?? 0}개</span></div>
        <div className="list-panel-search"><input aria-label="고객사 찾기" placeholder="고객사 이름 검색" value={filter} onChange={(event) => setFilter(event.target.value)} /></div>
        <div className="account-list scroll">{visible.map((c) => <button key={c.customerId} className={selectedId === c.customerId ? 'selected' : ''} onClick={() => { setSelectedId(c.customerId); setError(''); setNotice('') }}><span className="employee-avatar">{c.customerName.charAt(0)}</span><span><strong>{c.customerName}</strong><small>고객사 번호 {c.customerId}</small></span></button>)}
          {customers.data && !visible.length && <p className="empty-state">조회된 고객사가 없습니다.</p>}
        </div>
        <form className="list-panel-foot" onSubmit={create}><fieldset disabled={busy}>
          <label className="field">새 고객사 등록<span className="input-with-action"><input name="customerName" maxLength={100} placeholder="고객사명" required /><button className="button primary">등록</button></span></label>
        </fieldset></form>
      </section>
      {selected ? <CustomerDetails key={selected.customerId} customer={selected} onCustomerSaved={(name) => { customers.reload(); setNotice(`${name} 고객사 정보를 저장했습니다.`) }} /> : <div className="panel empty-state select-hint"><strong>고객사를 선택해 주세요</strong><p>왼쪽 목록에서 고객사를 선택하면 고객사명과 담당자를 관리할 수 있습니다.</p></div>}
    </div></RemoteState>
  </section>
}
