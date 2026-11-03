package com.prampt.career.dto;

import java.time.LocalDate;

/** 경력 INSERT 파라미터. IDENTITY로 생성된 CareerID를 받아야 해서 record가 아닌 클래스입니다. */
public class NewCareer {
    private Long careerId;
    private final String employeeId;
    private final CareerRequest req;

    public NewCareer(String employeeId, CareerRequest req) { this.employeeId = employeeId; this.req = req; }

    public Long getCareerId() { return careerId; }
    public void setCareerId(Long careerId) { this.careerId = careerId; }
    public String getEmployeeId() { return employeeId; }
    public String getCompanyName() { return req.companyName(); }
    public LocalDate getStartDate() { return req.startDate(); }
    public LocalDate getEndDate() { return req.endDate(); }
    public String getRoleDescription() { return req.roleDescription(); }
    public String getWorkDescription() { return req.workDescription(); }
}
