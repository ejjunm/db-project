import { useMemo, useState } from 'react'
import { Link } from 'react-router'
import { customerName, customers } from '../mocks/projectData'
import { hasPermission, PERMISSIONS } from '../services/permissions'

const statuses = ['전체', '예정', '수행 중', '종료', '중단']

export default function ProjectsPage({ projects, permissions }) {
  const [status, setStatus] = useState('전체')
  const [customerId, setCustomerId] = useState('')
  const [keyword, setKeyword] = useState('')
  const canDeleteProjects = hasPermission(permissions, PERMISSIONS.PROJECT_DELETE)

  const filteredProjects = useMemo(() => {
    const normalizedKeyword = keyword.trim().toLowerCase()
    return projects.filter((project) => {
      const matchesStatus = status === '전체' || project.status === status
      const matchesCustomer = !customerId || project.customerId === customerId
      const matchesKeyword = !normalizedKeyword
        || project.name.toLowerCase().includes(normalizedKeyword)
        || project.id.toLowerCase().includes(normalizedKeyword)
      return matchesStatus && matchesCustomer && matchesKeyword
    })
  }, [customerId, keyword, projects, status])

  const statusCount = (value) => projects.filter((project) => project.status === value).length

  return (
    <section className="content-page">
      <div className="page-header">
        <div>
          <p className="eyebrow">PROJECTS</p>
          <h1>프로젝트 목록</h1>
          <p>상태, 고객사, 프로젝트명으로 프로젝트를 조회합니다.</p>
        </div>
        {hasPermission(permissions, PERMISSIONS.PROJECT_CREATE) && <Link className="button primary compact" to="/projects/new">새 프로젝트 등록</Link>}
      </div>

      <div className="summary-grid four">
        {['예정', '수행 중', '종료', '중단'].map((item) => (
          <button key={item} className={`summary-card ${status === item ? 'selected' : ''}`} onClick={() => setStatus(item)}>
            <span>{item}</span><strong>{statusCount(item)}</strong>
          </button>
        ))}
      </div>

      <div className="panel filter-panel">
        <label>프로젝트 상태
          <select value={status} onChange={(event) => setStatus(event.target.value)}>
            {statuses.map((item) => <option key={item}>{item}</option>)}
          </select>
        </label>
        <label>고객사
          <select value={customerId} onChange={(event) => setCustomerId(event.target.value)}>
            <option value="">전체 고객사</option>
            {customers.map((customer) => <option key={customer.id} value={customer.id}>{customer.name}</option>)}
          </select>
        </label>
        <label className="filter-keyword">검색
          <input value={keyword} onChange={(event) => setKeyword(event.target.value)} placeholder="프로젝트명 또는 프로젝트 번호" />
        </label>
        <button className="button ghost filter-reset" onClick={() => { setStatus('전체'); setCustomerId(''); setKeyword('') }}>초기화</button>
      </div>

      <div className="panel table-panel">
        <div className="panel-heading"><div><h2>조회 결과</h2><p>총 {filteredProjects.length}건</p></div></div>
        <div className="table-scroll">
          <table>
            <thead><tr><th>프로젝트 번호</th><th>프로젝트명</th><th>고객사</th><th>기간</th><th>상태</th><th>관리</th></tr></thead>
            <tbody>
              {filteredProjects.map((project) => (
                <tr key={project.id}>
                  <td className="mono">{project.id}</td>
                  <td><strong>{project.name}</strong></td>
                  <td>{customerName(project.customerId)}</td>
                  <td>{project.startDate} ~ {project.endDate}</td>
                  <td><span className={`status-chip status-${project.status.replace(' ', '-')}`}>{project.status}</span></td>
                  <td><div className="table-actions"><Link className="table-link" to={`/projects/${project.id}`}>상세 보기 →</Link>{canDeleteProjects && <button className="delete-button" type="button" data-action="delete-project" data-project-id={project.id} title="백엔드 API 연결 예정" aria-label={`${project.name} 프로젝트 삭제`}>삭제</button>}</div></td>
                </tr>
              ))}
              {filteredProjects.length === 0 && <tr><td className="empty-cell" colSpan="6">조건에 맞는 프로젝트가 없습니다.</td></tr>}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  )
}
