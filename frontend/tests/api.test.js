import { test, afterEach } from 'node:test'
import assert from 'node:assert/strict'
import { api, query, ApiError } from '../src/services/api.js'
const originalFetch = globalThis.fetch
const originalWindow = globalThis.window
afterEach(() => { globalThis.fetch = originalFetch; globalThis.window = originalWindow })
test('JSON payload and session cookie are sent; 204 does not attempt JSON parsing', async () => {
  globalThis.fetch = async (url, options) => {
    assert.equal(url, '/api/assignments/1')
    assert.equal(options.credentials, 'include')
    assert.equal(options.method, 'DELETE')
    assert.equal(options.body, undefined)
    return new Response(null, { status: 204 })
  }
  assert.equal(await api('/assignments/1', { method: 'DELETE' }), null)
})
test('POST preserves backend field names and numeric customer ID', async () => {
  globalThis.fetch = async (url, options) => {
    assert.equal(url, '/api/projects')
    assert.deepEqual(JSON.parse(options.body), { projectName: 'Test', customerId: 1 })
    return Response.json({ projectId: 'P2026004' }, { status: 201 })
  }
  assert.deepEqual(await api('/projects', { method: 'POST', body: { projectName: 'Test', customerId: 1 } }), { projectId: 'P2026004' })
})
test('401 expires protected sessions but failed login does not dispatch expiry', async () => {
  let expired = 0
  globalThis.window = { dispatchEvent: () => { expired++ } }
  globalThis.fetch = async () => Response.json({ code: 'AUTH_REQUIRED', message: '로그인 필요' }, { status: 401 })
  await assert.rejects(api('/me'), (e) => e.status === 401 && e.message === '로그인 필요')
  await assert.rejects(api('/auth/login', { anonymous: true }))
  assert.equal(expired, 1)
})
test('403/409 retain meaningful server error without expiring session', async () => {
  const events = []
  globalThis.window = { dispatchEvent: (event) => events.push(event.type) }
  for (const status of [403, 409]) {
    globalThis.fetch = async () => Response.json({ message: '등록 불가', code: 'DAR-006' }, { status })
    await assert.rejects(api('/projects'), (e) => e.status === status && e.code === 'DAR-006')
  }
  // 403 only asks the app to re-read the role (it may have been changed by another manager).
  assert.deepEqual(events, ['access-denied'])
})
test('network errors, aborts and non-JSON proxy responses are distinguished', async () => {
  globalThis.fetch = async () => { throw new TypeError('network') }
  await assert.rejects(api('/me'), ApiError)
  const abort = new DOMException('aborted', 'AbortError')
  globalThis.fetch = async () => { throw abort }
  await assert.rejects(api('/me'), (e) => e === abort)
  globalThis.fetch = async () => new Response('<html>wrong target</html>')
  await assert.rejects(api('/me'), ApiError)
})
test('optional empty filters omitted; Korean values encoded and false retained', () => {
  const params = new URLSearchParams(query({ status: '', keyword: null, jobGroup: '개발', current: false }).slice(1))
  assert.equal(params.has('status'), false)
  assert.equal(params.get('jobGroup'), '개발')
  assert.equal(params.get('current'), 'false')
})
