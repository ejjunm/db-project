/**
 * B가 다른 담당(A·C)에게서 받아 쓰는 기능의 인터페이스. 임시 구현은 모두 실제 구현으로 교체됐습니다.
 *
 *   ProjectIdGenerator  A-공통4 채번          → com.prampt.common.id.ProjectIdService
 *   EmployeeRules       A 메서드 #1 투입 대상 → com.prampt.employee.EmployeeService
 *   EvaluationRules     C 메서드 #5 평가 여부 → com.prampt.project.EvaluationRulesAdapter (C의 EvaluationService.existsByProject 호출)
 *
 * A-공통2 경영진 권한 확인은 A의 @ManagerOnly 를 씁니다.
 * 패키지 이름(stub)은 A가 이 인터페이스를 구현하고 있어서 그대로 둡니다.
 */
package com.prampt.stub;
