package com.prampt.employee.dto;

import java.time.LocalDate;

/** A-21 초대 코드 재발급 응답. 원문은 이 응답에서 한 번만 보여 주고, 이전 코드는 바로 못 쓰게 됨 */
public record InviteResponse(String employeeId, String inviteCode, LocalDate inviteExpiresAt) {}
