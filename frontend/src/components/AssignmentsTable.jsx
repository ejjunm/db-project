export default function AssignmentsTable({ data, onCancel, onEdit, busy }) {
  const manageable = onCancel || onEdit
  return <div className="panel table-panel"><div className="panel-heading"><div><h2>투입 이력</h2><p>{data.baseDate} 기준 현재 투입 인원: {data.currentHeadcount}명 · 아래 목록은 전체 이력입니다.</p></div></div><div className="table-scroll"><table>
    <thead><tr><th>직원번호</th><th>이름</th><th>직무</th><th>투입 기간</th>{manageable && <th>관리</th>}</tr></thead>
    <tbody>{data.assignments.map((a) => <tr key={a.assignmentId}><td>{a.employeeId}</td><td><strong>{a.employeeName}</strong></td><td><span className={`role-chip ${a.role === 'PM' ? 'pm' : ''}`}>{a.role}</span></td><td>{a.assignStartDate} ~ {a.assignEndDate}</td>{manageable && <td><div className="table-actions">{onEdit && <button type="button" className="button ghost compact" disabled={busy} onClick={() => onEdit(a)}>기간 수정</button>}{onCancel && (a.assignStartDate > data.baseDate ? <button type="button" className="delete-button" disabled={busy} onClick={() => onCancel(a)}>투입 취소</button> : <span className="muted-note">시작됨</span>)}</div></td>}</tr>)}
      {data.assignments.length === 0 && <tr><td className="empty-cell" colSpan={manageable ? 5 : 4}>등록된 투입 정보가 없습니다.</td></tr>}</tbody>
  </table></div></div>
}
