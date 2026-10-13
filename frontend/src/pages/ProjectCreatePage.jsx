import { useState } from 'react'
import { Link, useNavigate } from 'react-router'
import { customers } from '../mocks/projectData'

export default function ProjectCreatePage({ onCreate }) {
  const navigate = useNavigate()
  const [error, setError] = useState('')

  function handleSubmit(event) {
    event.preventDefault()
    setError('')
    const data = new FormData(event.currentTarget)
    const project = {
      name: data.get('projectName').trim(),
      customerId: data.get('customerId'),
      startDate: data.get('startDate'),
      endDate: data.get('endDate'),
    }
    if (project.startDate > project.endDate) {
      setError('종료일은 시작일보다 빠를 수 없습니다.')
      return
    }
    const created = onCreate(project)
    navigate(`/projects/${created.id}`, { state: { created: true } })
  }

  return (
    <section className="content-page narrow-page">
      <div className="breadcrumb"><Link to="/projects">프로젝트 목록</Link><span>/</span><span>프로젝트 등록</span></div>
      <div className="page-header">
        <div><p className="eyebrow">NEW PROJECT</p><h1>프로젝트 등록</h1><p>프로젝트 기간과 발주처 정보를 입력합니다.</p></div>
      </div>
      <form className="panel form-panel" onSubmit={handleSubmit}>
        {error && <div className="form-message error" role="alert">{error}</div>}
        <div className="form-section-heading"><span>01</span><div><h2>기본 정보</h2><p>필수 항목을 모두 입력해 주세요.</p></div></div>
        <label className="field">프로젝트명<input name="projectName" placeholder="프로젝트명을 입력해 주세요" required maxLength="100" /></label>
        <label className="field">고객사<select name="customerId" required defaultValue=""><option value="" disabled>고객사를 선택해 주세요</option>{customers.map((customer) => <option key={customer.id} value={customer.id}>{customer.name}</option>)}</select></label>
        <div className="form-grid">
          <label className="field">시작일<input name="startDate" type="date" required /></label>
          <label className="field">종료일<input name="endDate" type="date" required /></label>
        </div>
        <div className="form-note"><strong>프로젝트 번호</strong><span>등록 시 시작연도를 기준으로 자동 생성됩니다.</span></div>
        <div className="form-actions"><Link className="button ghost" to="/projects">취소</Link><button className="button primary" type="submit">프로젝트 등록</button></div>
      </form>
    </section>
  )
}
