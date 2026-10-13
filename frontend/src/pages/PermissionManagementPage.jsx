import { useState } from 'react'
import { getUserPermissions, PERMISSION_GROUPS, PERMISSIONS, ROOT_MANAGER_EMAIL } from '../services/permissions'

export default function PermissionManagementPage({ accounts, permissionAssignments, onSave }) {
  const [selectedEmail, setSelectedEmail] = useState(accounts[0]?.email ?? '')
  const [drafts, setDrafts] = useState(() => Object.fromEntries(accounts.map((account) => [
    account.email,
    getUserPermissions(account, permissionAssignments),
  ])))
  const [notice, setNotice] = useState('')
  const selectedAccount = accounts.find((account) => account.email === selectedEmail)
  const selectedPermissions = drafts[selectedEmail] ?? []

  function handleToggle(permission, checked) {
    let next = checked
      ? [...new Set([...selectedPermissions, permission])]
      : selectedPermissions.filter((item) => item !== permission)

    if (checked && [PERMISSIONS.PROJECT_CREATE, PERMISSIONS.PROJECT_DELETE, PERMISSIONS.ASSIGNMENT_MANAGE, PERMISSIONS.ASSIGNMENT_DELETE].includes(permission)) {
      next = [...new Set([...next, PERMISSIONS.PROJECT_VIEW])]
    }
    if (!checked && permission === PERMISSIONS.PROJECT_VIEW) {
      next = next.filter((item) => ![PERMISSIONS.PROJECT_CREATE, PERMISSIONS.PROJECT_DELETE, PERMISSIONS.ASSIGNMENT_MANAGE, PERMISSIONS.ASSIGNMENT_DELETE].includes(item))
    }

    setDrafts((current) => ({ ...current, [selectedEmail]: next }))
    setNotice('')
  }

  function handleSave() {
    onSave(selectedAccount, selectedPermissions)
    setNotice(`${selectedAccount.name} 계정의 메뉴 권한을 저장했습니다.`)
  }

  return (
    <div className="content-page permission-page">
      <div className="page-header"><div><p className="eyebrow">ACCESS CONTROL</p><h1>계정별 권한 관리</h1><p>각 계정이 사용할 수 있는 메뉴와 기능을 설정합니다.</p></div></div>
      {notice && <div className="form-message success" role="status">{notice}</div>}
      <div className="permission-layout">
        <section className="panel account-selector">
          <div className="panel-heading"><div><h2>계정 목록</h2><p>권한을 수정할 계정을 선택하세요.</p></div><span>{accounts.length}명</span></div>
          <div className="account-list">{accounts.map((account) => <button type="button" key={account.email} className={account.email === selectedEmail ? 'selected' : ''} onClick={() => { setSelectedEmail(account.email); setNotice('') }}>
            <span className="employee-avatar">{account.name.charAt(0)}</span>
            <span><strong>{account.name}</strong><small>{account.email}</small></span>
            <span className={`role-badge ${account.authLevel === '경영진' ? 'manager' : ''}`}>{account.authLevel}</span>
          </button>)}</div>
        </section>

        {selectedAccount && <section className="panel permission-editor">
          <div className="panel-heading"><div><h2>{selectedAccount.name}의 메뉴 권한</h2><p>체크한 항목만 사이드바와 직접 URL에서 사용할 수 있습니다.</p></div><strong>{selectedPermissions.length}개 선택</strong></div>
          <div className="permission-groups">{PERMISSION_GROUPS.map((group) => <fieldset key={group.label}>
            <legend>{group.label}</legend>
            <div className="permission-options">{group.items.map((item) => {
              const locked = selectedAccount.email === ROOT_MANAGER_EMAIL && item.value === PERMISSIONS.PERMISSION_MANAGE
              return <label key={item.value} className={locked ? 'locked' : ''}>
                <input type="checkbox" checked={selectedPermissions.includes(item.value)} disabled={locked} onChange={(event) => handleToggle(item.value, event.target.checked)} />
                <span><strong>{item.label}</strong><small>{item.description}</small></span>
                {locked && <em>필수</em>}
              </label>
            })}</div>
          </fieldset>)}</div>
          <div className="permission-footer"><p>프로젝트 관련 작업 권한을 선택하면 프로젝트 조회 권한도 함께 부여됩니다.</p><div className="permission-footer-actions">{selectedAccount.email !== ROOT_MANAGER_EMAIL && <button className="button danger" type="button" data-action="delete-account" data-account-email={selectedAccount.email} title="백엔드 API 연결 예정">계정 삭제</button>}<button className="button primary" type="button" onClick={handleSave}>권한 저장</button></div></div>
        </section>}
      </div>
      <div className="notice">이 설정은 브라우저에만 저장되는 데모입니다. 실제 서비스에서는 서버와 데이터베이스에서 권한을 저장하고 모든 API 요청을 검사해야 합니다.</div>
    </div>
  )
}
