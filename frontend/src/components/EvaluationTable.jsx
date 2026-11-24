import { EVALUATION_TYPES } from '../services/domain'

// onDelete is passed only on the manager results page.
export default function EvaluationTable({ evaluations, onDelete, busy = false }) {
  const columns = onDelete ? 6 : 5
  return <div className="panel table-panel"><div className="panel-heading"><h2>평가 내역 · {evaluations.length}건</h2></div>
    <div className="table-scroll"><table><thead><tr><th>프로젝트</th><th>유형 / 대상</th><th>업무 평가</th><th>소통 평가</th><th>평가일</th>{onDelete && <th>관리</th>}</tr></thead><tbody>
      {evaluations.map((row) => <tr key={row.evaluationId}>
        <td>{row.projectName}<br />{row.projectId}</td>
        <td>{EVALUATION_TYPES[row.evaluationType]}<br />{row.evaluateeEmployeeName} · {row.evaluateeEmployeeId}</td>
        <td className="wrap-cell">{row.workScore} / 5<p>{row.workComment || '의견 없음'}</p></td>
        <td className="wrap-cell">{row.commScore} / 5<p>{row.commComment || '의견 없음'}</p></td>
        <td>{row.evaluationDate}</td>
        {onDelete && <td><button type="button" className="delete-button" disabled={busy} onClick={() => onDelete(row)} aria-label={`${row.evaluateeEmployeeName} ${EVALUATION_TYPES[row.evaluationType]} 삭제`}>삭제</button></td>}
      </tr>)}
      {evaluations.length === 0 && <tr><td colSpan={columns} className="empty-cell">조회 가능한 평가가 없습니다.</td></tr>}
    </tbody></table></div>
  </div>
}
