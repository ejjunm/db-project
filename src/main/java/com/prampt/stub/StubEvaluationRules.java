package com.prampt.stub;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** 임시: C 메서드 #5가 나오기 전까지 Evaluation을 직접 읽습니다. */
@Profile("oracle")
@Component
public class StubEvaluationRules implements EvaluationRules {
    private final StubMapper mapper;

    public StubEvaluationRules(StubMapper mapper) { this.mapper = mapper; }

    @Override
    public boolean hasEvaluation(String projectId) {
        return mapper.existsEvaluation(projectId);
    }
}
