package com.prampt.employee;

import com.prampt.common.code.CodeValues;
import com.prampt.stub.EmployeeRules;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.annotation.Propagation;

/**
 * 다른 담당에게 제공하는 직원 메서드 ('서로 호출하는 메서드' 시트).
 *   #1 findForAssignment → B-10 투입 등록 (기존 StubEmployeeRules 대체)
 *   #9 isActive          → C-12 평가 등록 (피평가자 재직 확인)
 */
@Profile("oracle")
@Service
@Transactional(readOnly = true)
public class EmployeeService implements EmployeeRules {
    private final EmployeeMapper mapper;

    public EmployeeService(EmployeeMapper mapper) { this.mapper = mapper; }

    /** #1. 없는 직원이면 empty → B에서 404. assignable = 개발 직군 && 재직 (DAR-008). */
    @Override
    public Optional<AssignableEmployee> findForAssignment(String employeeId) {
        return Optional.ofNullable(mapper.findAssignable(employeeId));
    }

    /** #9. 재직 중이면 true. 없는 직원이거나 퇴직이면 false (DAR-009). */
    public boolean isActive(String employeeId) {
        return CodeValues.ACTIVE.equals(mapper.findEmploymentStatus(employeeId));
    }

    /** 평가 등록 중 퇴직 처리가 끼어들지 않도록 직원 행을 잠근 뒤 재직 여부를 확인한다. */
    @Transactional(propagation = Propagation.MANDATORY)
    public boolean lockActive(String employeeId) {
        var row = mapper.lockForUpdate(employeeId);
        return row != null && CodeValues.ACTIVE.equals(row.employmentStatus());
    }
}
