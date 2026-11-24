export class ApiError extends Error {
  constructor(message, status = 0, code = '') {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
  }
}

// Same-origin requests use the Vite /api proxy and the server's session cookie.
export async function api(path, { method = 'GET', body, signal, anonymous = false } = {}) {
  let response
  try {
    response = await fetch(`/api${path}`, {
      method, credentials: 'include', signal,
      headers: { Accept: 'application/json', ...(body === undefined ? {} : { 'Content-Type': 'application/json' }) },
      ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    })
  } catch (error) {
    if (error.name === 'AbortError') throw error
    throw new ApiError('서버에 연결할 수 없습니다. 잠시 후 다시 시도해 주세요.')
  }
  const text = await response.text()
  let data
  try { data = text ? JSON.parse(text) : null } catch { data = null }
  if (!response.ok) {
    if (response.status === 401 && !anonymous && typeof window !== 'undefined') {
      window.dispatchEvent(new Event('session-expired'))
    }
    // The server re-reads the account on every request, so 403 may mean the role was changed meanwhile.
    if (response.status === 403 && !anonymous && typeof window !== 'undefined') {
      window.dispatchEvent(new Event('access-denied'))
    }
    const fallback = response.status === 403 ? '이 작업에 대한 권한이 없습니다.'
      : response.status === 404 ? '요청한 정보를 찾을 수 없습니다.'
        : '요청을 처리하지 못했습니다. 잠시 후 다시 시도해 주세요.'
    throw new ApiError(data?.message || fallback, response.status, data?.code)
  }
  if (response.status !== 204 && data === null) throw new ApiError('서버 응답을 확인할 수 없습니다. 연결 설정을 확인해 주세요.')
  return data
}

export function query(values) {
  const params = new URLSearchParams()
  Object.entries(values).forEach(([key, value]) => {
    if (value !== '' && value !== undefined && value !== null) params.set(key, String(value))
  })
  return params.size ? `?${params}` : ''
}
