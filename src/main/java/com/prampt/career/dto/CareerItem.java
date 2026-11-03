package com.prampt.career.dto;

import java.time.LocalDate;

/** 경력 한 건 (A-08, A-14) */
public record CareerItem(Long careerId, String companyName, LocalDate startDate, LocalDate endDate,
                         String roleDescription, String workDescription) {}
