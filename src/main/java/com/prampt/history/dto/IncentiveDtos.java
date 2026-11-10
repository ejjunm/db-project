package com.prampt.history.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public final class IncentiveDtos {
    private IncentiveDtos() {}
    public record Row(String employeeId, String employeeName, String employmentStatus, Integer totalCareerMonths,
                      Long assignmentId, String projectId, String projectName, String role,
                      LocalDate assignStartDate, LocalDate assignEndDate) {}
    public record Assignment(Long assignmentId, String projectId, String projectName, String role,
                             LocalDate assignStartDate, LocalDate assignEndDate) {}
    public record AverageRow(String employeeId, String projectId, String evaluationType, Long evaluationCount,
                             BigDecimal workScoreAverage, BigDecimal commScoreAverage) {}
    public record Average(String projectId, String evaluationType, Long evaluationCount,
                          BigDecimal workScoreAverage, BigDecimal commScoreAverage) {}
    public record Employee(String employeeId, String employeeName, String employmentStatus,
                           Integer totalCareerMonths, String totalCareerText,
                           List<Assignment> assignments, List<Average> evaluationAverages) {}
    public record Report(LocalDate from, LocalDate to, LocalDate careerAsOfDate, List<Employee> employees) {}
}
