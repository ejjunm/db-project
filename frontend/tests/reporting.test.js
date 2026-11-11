import { test } from 'node:test'
import assert from 'node:assert/strict'
import { periodError, historyDateError } from '../src/services/reporting.js'

test('incentive range accepts all history and inclusive same-day range; rejects partial and reversed ranges', () => {
  assert.equal(periodError('', ''), '')
  assert.equal(periodError('2026-11-11', '2026-11-11'), '')
  assert.ok(periodError('2026-11-11', ''))
  assert.ok(periodError('', '2026-11-11'))
  assert.ok(periodError('2026-11-12', '2026-11-11'))
})
test('history lookup includes today and rejects future or missing dates', () => {
  assert.equal(historyDateError('2026-11-11', '2026-11-11'), '')
  assert.equal(historyDateError('2025-01-01', '2026-11-11'), '')
  assert.ok(historyDateError('2026-11-12', '2026-11-11'))
  assert.ok(historyDateError('', '2026-11-11'))
})
