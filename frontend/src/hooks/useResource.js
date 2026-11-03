import { useEffect, useState } from 'react'
import { api } from '../services/api'

export default function useResource(path) {
  const [version, setVersion] = useState(0)
  const [state, setState] = useState({ key: '', data: null, error: null })
  const key = `${path}:${version}`
  useEffect(() => {
    if (!path) return
    const controller = new AbortController()
    api(path, { signal: controller.signal }).then(
      (data) => { if (!controller.signal.aborted) setState({ key, data, error: null }) },
      (error) => { if (!controller.signal.aborted) setState({ key, data: null, error }) },
    )
    return () => controller.abort()
  }, [path, key])
  const current = state.key === key
  return {
    data: current ? state.data : null,
    error: current ? state.error : null,
    loading: Boolean(path) && !current,
    reload: () => setVersion((value) => value + 1),
  }
}
