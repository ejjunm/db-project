package com.prampt.stub;

/** C 메서드 #5. 프로젝트에 평가가 등록됐는지 (DAR-014). */
public interface EvaluationRules {
    boolean hasEvaluation(String projectId);
    /** 기존 고객평가의 담당자가 변경할 발주처 소속이 아닌지 (DAR-009). */
    boolean hasCustomerEvaluationOutsideCustomer(String projectId, long customerId);
}
