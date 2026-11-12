import test from 'node:test'
import assert from 'node:assert/strict'
import { careerError, hrChanges } from '../src/services/employeeForms.js'

test('career dates respect hire-date boundary and inclusive overlaps while editing excludes itself', () => {
  const existing = [{ careerId: 7, startDate: '2022-01-01', endDate: '2022-06-30' }]
  const body = { companyName: '이전 회사', startDate: '2022-06-30', endDate: '2022-12-31' }
  assert.ok(careerError(body, '2023-01-01', existing))
  assert.equal(careerError({ ...body, startDate: '2022-07-01' }, '2023-01-01', existing), '')
  assert.ok(careerError({ ...body, endDate: '2023-01-01' }, '2023-01-01', [], 7))
  assert.equal(careerError({ ...body, startDate: '2022-01-01', endDate: '2022-06-30' }, '2023-01-01', existing, 7), '')
})

test('HR patch preserves masked RRN and unchanged fields; only explicit replacement is sent', () => {
  const employee = { techGrade: null, hireDate: '2024-01-01', jobGroup: '개발', rrn: '000000-*******' }
  assert.deepEqual(hrChanges({ techGrade: '', hireDate: employee.hireDate, jobGroup: employee.jobGroup, rrn: '' }, employee), {})
  assert.deepEqual(hrChanges({ techGrade: '중급', hireDate: employee.hireDate, jobGroup: '연구개발', rrn: ' 900101-1234567 ' }, employee), {
    techGrade: '중급', jobGroup: '연구개발', rrn: '900101-1234567',
  })
})
