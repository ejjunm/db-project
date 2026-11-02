package com.prampt.evaluation.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public final class EvaluationDtos {
    private EvaluationDtos() {}
    public record Item(Long evaluationId, String projectId, String projectName, String evaluationType,
                       String evaluateeEmployeeId, String evaluateeEmployeeName,
                       Integer workScore, String workComment, Integer commScore, String commComment,
                       LocalDate evaluationDate) {}
    public record Average(String evaluationType, Long evaluationCount,
                          BigDecimal workScoreAverage, BigDecimal commScoreAverage) {}
    public record Results(List<Average> averages, List<Item> evaluations) {}
}
