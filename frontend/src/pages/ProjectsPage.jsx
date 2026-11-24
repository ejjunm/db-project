import { useState } from 'react'
import { Link } from 'react-router'
import useResource from '../hooks/useResource'
import RemoteState from '../components/RemoteState'
import PageHeader from '../components/PageHeader'
import Icon from '../components/Icon'
import { query } from '../services/api'
import { STATUSES } from '../services/domain'

export default function ProjectsPage() {
  const [filters, setFilters] = useState({})
  const projects = useResource(`/projects${query(filters)}`)
  const customers = useResource('/customers')
  function applyFilters(next) {
    setFilters(next)
    if (query(next) === query(filters)) projects.reload()
  }
  function search(event) {
    event.preventDefault()
    const values = Object.fromEntries(new FormData(event.currentTarget))
    applyFilters({ ...values, keyword: values.keyword.trim() })
  }
  return <section className="content-page">
    <PageHeader eyebrow="PROJECTS" title="프로젝트 관리" description="상태는 착수일·종료일·중단일로 자동 계산됩니다. 상태 카드를 누르면 해당 상태만 조회합니다." actions={<Link className="button primary" to="/projects/new"><Icon name="plus" />새 프로젝트 등록</Link>} />
    <div className="summary-grid four">{Object.entries(STATUSES).map(([code, label]) => <button className={`summary-card ${filters.status === code ? 'selected' : ''}`} key={code} onClick={() => applyFilters({ ...filters, status: code })}><span>{label}</span><strong>{projects.data?.statusCounts?.[code] ?? '—'}</strong></button>)}</div>
    <RemoteState resource={customers}><form className="panel filter-panel" onSubmit={search} key={JSON.stringify(filters)}>
      <label>프로젝트 상태<select name="status" defaultValue={filters.status || ''}><option value="">전체</option>{Object.entries(STATUSES).map(([code, label]) => <option key={code} value={code}>{label}</option>)}</select></label>
      <label>고객사<select name="customerId" defaultValue={filters.customerId || ''}><option value="">전체</option>{customers.data?.map((customer) => <option key={customer.customerId} value={customer.customerId}>{customer.customerName}</option>)}</select></label>
      <label>프로젝트명 / 번호<input name="keyword" defaultValue={filters.keyword || ''} placeholder="예: 물류 또는 P2026003" /></label><div className="table-actions"><button className="button primary">검색</button><button type="button" className="button ghost" onClick={(event) => { event.currentTarget.form.reset(); applyFilters({}) }}>초기화</button></div>
    </form></RemoteState>
    <RemoteState resource={projects}><div className="panel table-panel"><div className="panel-heading"><h2>조회 결과 · {projects.data?.projects.length ?? 0}건</h2></div><div className="table-scroll"><table>
      <thead><tr><th>프로젝트 번호</th><th>프로젝트명</th><th>고객사</th><th>기간 / 중단일</th><th>상태</th><th>상세</th></tr></thead>
      <tbody>{projects.data?.projects.map((project) => <tr key={project.projectId}><td>{project.projectId}</td><td><Link className="row-title" to={`/projects/${project.projectId}`}>{project.projectName}</Link></td><td>{project.customerName}</td><td>{project.startDate} ~ {project.endDate}{project.suspendDate && <div>중단일: {project.suspendDate}</div>}</td><td><span className={`status-chip ${project.status}`}>{STATUSES[project.status] || project.status}</span></td><td><Link to={`/projects/${project.projectId}`}>상세 보기 →</Link></td></tr>)}
        {projects.data?.projects.length === 0 && <tr><td colSpan={6} className="empty-cell">조건에 맞는 프로젝트가 없습니다.</td></tr>}</tbody>
    </table></div></div></RemoteState>
  </section>
}
