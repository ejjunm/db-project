package com.prampt.employee.dto;

import com.prampt.common.BusinessException;
import com.prampt.common.code.CodeValues;
import com.prampt.common.security.RrnCipher;
import jakarta.validation.constraints.Pattern;
import java.time.LocalDate;
import org.springframework.http.HttpStatus;

/**
 * A-15 인사정보 변경 (인사관리·경영진). 바꿀 것만 보냄 (null = 그대로).
 * 투입 관련 검사(DAR-005, DAR-008)는 B의 메서드를 받아 서비스에서 합니다.
 * 직원번호는 입사연도가 바뀌어도 그대로입니다.
 */
public record HrUpdateRequest(
    @Pattern(regexp = CodeValues.TECH_GRADE) String techGrade,
    String rrn,
    LocalDate hireDate,
    @Pattern(regexp = CodeValues.JOB_GROUP) String jobGroup
) {
    /** 하나도 안 보냈으면 400, 주민번호는 숫자 13자리로 정리. */
    public HrUpdateRequest checked() {
        if (techGrade == null && rrn == null && hireDate == null && jobGroup == null) {
            throw new BusinessException("SER-005", HttpStatus.BAD_REQUEST, "변경할 항목을 하나 이상 보내세요.");
        }
        return new HrUpdateRequest(techGrade, rrn == null ? null : RrnCipher.normalize(rrn), hireDate, jobGroup);
    }
}
