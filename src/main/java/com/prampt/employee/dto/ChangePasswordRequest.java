package com.prampt.employee.dto;

import com.prampt.common.security.PasswordPolicy;
import jakarta.validation.constraints.NotBlank;

/** A-07 비밀번호 변경. 현재 비밀번호가 틀리면 400 (401 아님: 프론트가 세션 만료로 오해함). */
public record ChangePasswordRequest(@NotBlank String currentPassword, @NotBlank String newPassword) {
    /** 새 비밀번호 형식 검사 (SER-002). 현재 비밀번호 확인은 DB 조회 후 서비스에서. */
    public ChangePasswordRequest checked() {
        PasswordPolicy.validate(newPassword);
        return this;
    }
}
