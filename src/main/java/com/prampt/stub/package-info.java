/**
 * 임시 코드. B가 다른 담당(A·C)에게서 받아 쓸 기능을 실제 구현이 나오기 전까지 대신합니다.
 *
 * 인터페이스 (B가 필요한 기능의 모양)
 *   ProjectIdGenerator  A-공통4 채번 서비스
 *   EmployeeRules       A 메서드 #1 투입 대상 확인
 *   EvaluationRules     C 메서드 #5 평가 등록 여부
 * 임시 구현: StubEvaluationRules와 StubMapper (C 테이블을 직접 읽음)
 *
 * A 구현 완료 (임시 구현 삭제됨):
 *   ProjectIdGenerator → com.prampt.common.id.ProjectIdService
 *   EmployeeRules      → com.prampt.employee.EmployeeService
 *
 * A-공통2 경영진 권한 확인은 A의 @ManagerOnly로 교체했습니다.
 *
 * 실제 구현이 나오면 B 코드의 import를 실제 클래스로 바꾸고 이 패키지를 통째로 지웁니다.
 * (resources/mapper/stub/StubMapper.xml 도 함께)
 */
package com.prampt.stub;
