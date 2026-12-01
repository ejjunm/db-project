import test from 'node:test'
import assert from 'node:assert/strict'
import { careerError, hrChanges, inviteCodeValue, managementLimits, registerError, sameSkillName, skillNameError } from '../src/services/employeeForms.js'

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

test('only executives change roles; HR cannot touch privileged accounts; nobody edits their own record', () => {
  const hr = { employeeId: '20200007', authLevel: '인사관리' }
  const ceo = { employeeId: '20110001', authLevel: '경영진' }
  const executive = { ...ceo, jobGroup: '경영관리', loginId: 'ceo@prampt.co.kr', employmentStatus: '재직' }
  const peerHr = { employeeId: '20160004', authLevel: '인사관리', jobGroup: '경영관리', loginId: 'hr2@prampt.co.kr', employmentStatus: '재직' }
  for (const target of [executive, peerHr]) {
    const locked = managementLimits(hr, target)
    assert.equal(locked.lockedAccount, true)
    assert.equal(locked.resetPassword || locked.changeStatus || locked.changeAuth, false)
    assert.equal(locked.editHr, true, 'HR still keeps the HR record up to date')
  }
  const developer = { employeeId: '20260011', authLevel: '일반직원', jobGroup: '개발', loginId: null, employmentStatus: '재직' }
  const forHr = managementLimits(hr, developer)
  assert.equal(forHr.changeAuth, false, 'roles are granted by executives')
  assert.deepEqual(forHr.authOptions, ['일반직원'])
  assert.equal(forHr.resetPassword, false, 'no account yet')
  assert.equal(forHr.reissueInvite, true)
  assert.equal(managementLimits(hr, { ...developer, loginId: 'x@prampt.co.kr' }).resetPassword, true)
  assert.deepEqual(managementLimits(ceo, { ...developer, jobGroup: '경영관리' }).authOptions, ['일반직원', '인사관리', '경영진'])
  assert.equal(managementLimits(ceo, { ...developer, jobGroup: '경영관리' }).hrRoleBlocked, false)
  assert.equal(managementLimits(ceo, developer).hrRoleBlocked, true, 'shown as unavailable with the reason')
  assert.equal(managementLimits(ceo, peerHr).resetPassword, true)
  const own = managementLimits(hr, { ...peerHr, employeeId: hr.employeeId })
  assert.equal(own.changeStatus || own.editHr, false, 'own record is handled by someone else')
})

test('invite codes ignore case, spaces and the hyphen', () => {
  assert.equal(inviteCodeValue(' prmt-7k2q '), 'PRMT7K2Q')
  assert.equal(inviteCodeValue('PRMT 7K2Q'), 'PRMT7K2Q')
})

test('skill names follow the server rule and compare like the unique index', () => {
  assert.equal(skillNameError('  Premiere   Pro '), '')
  assert.equal(skillNameError('고객 관계 관리(CRM)'), '')
  for (const bad of ['', '-Java', 'Java<script>', '가'.repeat(31)]) assert.ok(skillNameError(bad), bad)
  assert.ok(sameSkillName('Spring Boot', 'springboot'))
  assert.equal(sameSkillName('자바스크립트', 'JavaScript'), false, 'aliases are left to HR merge')
})

test('new hires can be registered up to a year ahead', () => {
  const form = { employeeName: '한지민', rrn: '030305-4123456', hireDate: '2026-12-14' }
  assert.equal(registerError(form, '2026-12-01'), '')
  assert.ok(registerError({ ...form, hireDate: '2027-12-03' }, '2026-12-01'))
  assert.ok(registerError({ ...form, rrn: '0303054' }, '2026-12-01'))
  assert.ok(registerError({ ...form, employeeName: '  ' }, '2026-12-01'))
})
