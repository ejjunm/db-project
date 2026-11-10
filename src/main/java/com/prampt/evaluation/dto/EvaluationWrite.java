package com.prampt.evaluation.dto;

import java.time.LocalDate;

/** IDENTITY 반환값을 받는 내부 객체. 외부 요청에 바인딩하지 않는다. */
public final class EvaluationWrite {
    public Long evaluationId;
    public final String projectId, evaluationType, evaluateeEmployeeId, evaluatorEmployeeId, inputByEmployeeId;
    public final Long evaluatorContactId;
    public final int workScore, commScore;
    public final String workComment, commComment;
    public final LocalDate evaluationDate;

    public EvaluationWrite(String projectId, EvaluationInput input, String actorId, LocalDate today) {
        this.projectId = projectId;
        this.evaluationType = input.evaluationType();
        this.evaluateeEmployeeId = input.evaluateeEmployeeId();
        boolean customer = "고객".equals(evaluationType);
        this.evaluatorEmployeeId = customer ? null : actorId;
        this.inputByEmployeeId = customer ? actorId : null;
        this.evaluatorContactId = input.evaluatorContactId();
        this.workScore = input.workScore().intValueExact();
        this.commScore = input.commScore().intValueExact();
        this.workComment = input.workComment();
        this.commComment = input.commComment();
        this.evaluationDate = today;
    }
}
