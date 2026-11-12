import { useState } from 'react'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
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
    <h3>{contact ? '담당자 수정' : '담당자 등록'}</h3>
    {error && <p className="form-message error" role="alert">{error}</p>}
    <fieldset disabled={busy}>
      <label className="field">담당자명<input name="contactName" defaultValue={contact?.contactName || ''} maxLength={50} required /></label>
      <label className="field">연락처<input name="contactInfo" defaultValue={contact?.contactInfo || ''} maxLength={100} placeholder="이메일 또는 전화번호 (선택)" /></label>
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
  return <div>
    <h2>{customer.customerName} · 담당자 관리</h2>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <form className="panel form-panel" onSubmit={rename}><fieldset disabled={busy}>
      <label className="field">고객사명<input name="customerName" defaultValue={customer.customerName} maxLength={100} required /></label><button className="button primary">고객사명 저장</button>
    </fieldset></form>
    <RemoteState resource={contacts}>
      <div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>담당자명</th><th>연락처</th><th>관리</th></tr></thead><tbody>
        {contacts.data?.map((contact) => <tr key={contact.contactId}><td>{contact.contactName}</td><td className="wrap-cell">{contact.contactInfo || '—'}</td><td><button className="button ghost compact" disabled={busy} onClick={() => { setError(''); setNotice(''); setEditing(contact) }}>수정</button></td></tr>)}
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
  return <section className="content-page"><h1>고객사 및 담당자 관리</h1>
    {error && <p className="form-message error" role="alert">{error}</p>}{notice && <p className="form-message success" role="status">{notice}</p>}
    <form className="panel form-panel" onSubmit={create}><fieldset disabled={busy}>
      <label className="field">새 고객사명<input name="customerName" maxLength={100} required /></label><button className="button primary">고객사 등록</button>
    </fieldset></form>
    <RemoteState resource={customers}><div className="permission-layout"><div>
      <label className="field">고객사 찾기<input value={filter} onChange={(event) => setFilter(event.target.value)} /></label>
      <section className="panel account-list">{customers.data?.filter((c) => c.customerName.toLowerCase().includes(filter.trim().toLowerCase())).map((c) => <button key={c.customerId} className={selectedId === c.customerId ? 'selected' : ''} onClick={() => { setSelectedId(c.customerId); setError(''); setNotice('') }}><span className="employee-avatar">{c.customerName.charAt(0)}</span><span><strong>{c.customerName}</strong><small>고객사 번호 {c.customerId}</small></span></button>)}
        {customers.data && !customers.data.some((c) => c.customerName.toLowerCase().includes(filter.trim().toLowerCase())) && <p className="empty-state">조회된 고객사가 없습니다.</p>}
      </section>
    </div>{selected ? <CustomerDetails key={selected.customerId} customer={selected} onCustomerSaved={(name) => { customers.reload(); setNotice(`${name} 고객사 정보를 저장했습니다.`) }} /> : <p>고객사를 선택하면 담당자를 관리할 수 있습니다.</p>}</div></RemoteState>
  </section>
}
