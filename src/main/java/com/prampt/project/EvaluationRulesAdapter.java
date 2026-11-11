package com.prampt.project;

import com.prampt.evaluation.service.EvaluationService;
import com.prampt.stub.EvaluationRules;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/**
 * C 메서드 #5 평가 등록 여부를 B가 쓰는 EvaluationRules 로 연결합니다 (DAR-014).
 * B는 프로젝트를 먼저 조회·잠금한 뒤에 호출하므로 projectId는 항상 존재하는 형식의 값입니다.
 */
@Profile("oracle")
@Component
public class EvaluationRulesAdapter implements EvaluationRules {
    private final EvaluationService evaluationService;

    public EvaluationRulesAdapter(EvaluationService evaluationService) {
        this.evaluationService = evaluationService;
    }

    @Override
    public boolean hasEvaluation(String projectId) {
        return evaluationService.existsByProject(projectId);
    }

    @Override
    public boolean hasCustomerEvaluationOutsideCustomer(String projectId, long customerId) {
        return evaluationService.hasCustomerEvaluationOutsideCustomer(projectId, customerId);
    }
}
