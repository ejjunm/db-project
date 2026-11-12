import { Link } from 'react-router'

export default function HistoryTable({ rows }) {
  return <div className="table-scroll"><table>
    <thead><tr><th>직원</th><th>프로젝트</th><th>직무</th><th>투입 기간</th></tr></thead>
    <tbody>{rows.map((row) => <tr key={row.assignmentId}>
      <td><strong>{row.employeeName}</strong><br />{row.employeeId}</td>
      <td><Link to={`/projects/${row.projectId}`}>{row.projectName}</Link><br />{row.projectId}</td>
      <td><span className={`role-chip ${row.role === 'PM' ? 'pm' : ''}`}>{row.role}</span></td><td>{row.assignStartDate} ~ {row.assignEndDate}</td>
    </tr>)}{rows.length === 0 && <tr><td colSpan={4} className="empty-cell">조회 조건에 해당하는 투입 이력이 없습니다.</td></tr>}</tbody>
  </table></div>
}
