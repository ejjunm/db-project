export default function RemoteState({ resource, children }) {
  if (resource.loading) return <p className="panel loading-state" role="status">불러오는 중…</p>
  if (resource.error) return <div className="form-message error" role="alert"><p>{resource.error.message}</p><button type="button" className="button ghost" onClick={resource.reload}>다시 시도</button></div>
  return children
}
