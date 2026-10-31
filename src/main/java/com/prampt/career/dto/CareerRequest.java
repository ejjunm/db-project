package com.prampt.career.dto;

import jakarta.validation.constraints.*;
import java.time.LocalDate;

/** A-09 경력 등록, A-10 경력 수정. 날짜 규칙은 CareerPolicy (DAR-003). 길이 제한은 DB 정의서 확정 후 맞춤. */
public record CareerRequest(
    @NotBlank @Size(max = 100) String companyName,
    @NotNull LocalDate startDate,
    @NotNull LocalDate endDate,
    @Size(max = 100) String roleDescription,
    @Size(max = 1000) String workDescription
) {}
