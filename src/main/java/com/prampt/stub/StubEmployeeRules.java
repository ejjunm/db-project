package com.prampt.stub;

import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** 임시: A 메서드 #1이 나오기 전까지 Employee를 직접 읽습니다. */
@Profile("oracle")
@Component
public class StubEmployeeRules implements EmployeeRules {
    private final StubMapper mapper;

    public StubEmployeeRules(StubMapper mapper) { this.mapper = mapper; }

    @Override
    public Optional<AssignableEmployee> findForAssignment(String employeeId) {
        return Optional.ofNullable(mapper.findAssignableEmployee(employeeId));
    }
}
