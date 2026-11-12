import { test } from 'node:test'
import assert from 'node:assert/strict'
import { canEvaluate, evaluatedTargets, evaluationError, evaluationOpenDate, evaluationPayload, evaluationProjects, evaluationResultError, evaluationTypesFor } from '../src/services/evaluations.js'

const pm = '20240001', peer = '20240002'
const members = [{ employeeId: pm, roles: ['PM', '테스터'] }, { employeeId: peer, roles: ['프로그래머'] }]
const values = { evaluationType: 'PM', evaluateeEmployeeId: peer, workScore: '4', commScore: '5', workComment: ' 평가 ', commComment: '' }

test('evaluation type follows project participation and PM role, not global manager privileges', () => {
  assert.deepEqual(evaluationTypesFor(members, pm), ['PM', '고객'])
  assert.deepEqual(evaluationTypesFor(members, peer), ['동료'])
  assert.deepEqual(evaluationTypesFor(members, '20249999'), [])
  assert.ok(evaluationError(evaluationPayload({ ...values, evaluationType: '동료' }), members, pm))
})

test('evaluation request sends integer scores and excludes client identity/date and irrelevant contact', () => {
  const body = evaluationPayload({ ...values, evaluatorContactId: '10', evaluatorEmployeeId: '20249999', evaluationDate: '2020-01-01' })
  assert.deepEqual(body, { evaluationType: 'PM', evaluateeEmployeeId: peer, workScore: 4, commScore: 5, workComment: '평가', commComment: null })
  assert.equal(evaluationError(body, members, pm), '')
  assert.equal(evaluationPayload({ ...values, evaluationType: '고객', evaluatorContactId: '10' }).evaluatorContactId, 10)
})

test('PM customer entry may target self while employee self evaluation and missing contact are blocked', () => {
  assert.match(evaluationError(evaluationPayload({ ...values, evaluateeEmployeeId: pm }), members, pm), /자기 자신/)
  assert.equal(evaluationError(evaluationPayload({ ...values, evaluationType: '고객', evaluateeEmployeeId: pm, evaluatorContactId: '1' }), members, pm), '')
  assert.ok(evaluationError(evaluationPayload({ ...values, evaluationType: '고객', evaluatorContactId: '' }), members, pm))
  assert.ok(evaluationError(evaluationPayload({ ...values, evaluateeEmployeeId: '20249999' }), members, pm))
})

test('evaluation score and comment boundaries match registration contract', () => {
  for (const score of ['', '0', '6', '1.5', 'NaN']) assert.ok(evaluationError(evaluationPayload({ ...values, workScore: score }), members, pm))
  assert.equal(evaluationError(evaluationPayload({ ...values, workComment: '가'.repeat(1000) }), members, pm), '')
  assert.ok(evaluationError(evaluationPayload({ ...values, workComment: '가'.repeat(1001) }), members, pm))
})

test('manager results require at least one valid scope and allow intersecting employee/project filters', () => {
  assert.ok(evaluationResultError({}))
  assert.equal(evaluationResultError({ employeeId: peer }), '')
  assert.equal(evaluationResultError({ employeeId: peer, projectId: 'P2026001', type: '고객' }), '')
  assert.ok(evaluationResultError({ projectId: 'invalid' }))
  assert.ok(evaluationResultError({ projectId: 'P2026001', type: 'customer' }))
})

test('already evaluated targets are counted per project and type', () => {
  const written = [
    { projectId: 'P2026009', evaluationType: 'PM', evaluateeEmployeeId: peer },
    { projectId: 'P2026009', evaluationType: '고객', evaluateeEmployeeId: peer },
    { projectId: 'P2026009', evaluationType: '고객', evaluateeEmployeeId: peer },
    { projectId: 'P2026002', evaluationType: 'PM', evaluateeEmployeeId: '20240003' },
  ]
  assert.deepEqual([...evaluatedTargets(written, 'P2026009', 'PM')], [[peer, 1]])
  assert.equal(evaluatedTargets(written, 'P2026009', '고객').get(peer), 2)
  assert.equal(evaluatedTargets(written, 'P2026009', '동료').size, 0)
  assert.equal(evaluatedTargets([], 'P2026009', 'PM').size, 0)
})

test('only projects whose actual end date has passed are open for evaluation', () => {
  assert.equal(canEvaluate('2026-11-11', '2026-11-12'), true)
  assert.equal(canEvaluate('2026-11-12', '2026-11-12'), false)
  assert.equal(canEvaluate(undefined, '2026-11-12'), false)
  assert.equal(evaluationOpenDate('2026-12-31'), '2027-01-01')
  const history = [
    { projectId: 'P2026004', projectName: '진행', projectActualEndDate: '2027-03-31' },
    { projectId: 'P2026009', projectName: '종료', projectActualEndDate: '2026-09-30' },
    { projectId: 'P2026009', projectName: '종료', projectActualEndDate: '2026-09-30' },
    { projectId: 'P2026003', projectName: '중단', projectActualEndDate: '2026-05-15' },
  ]
  assert.deepEqual(evaluationProjects(history, '2026-11-12').map((project) => [project.projectId, project.open]),
    [['P2026009', true], ['P2026003', true], ['P2026004', false]])
})
