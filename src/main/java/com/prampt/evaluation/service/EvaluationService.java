package com.prampt.evaluation.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.evaluation.dto.EvaluationDtos.*;
import com.prampt.evaluation.mapper.EvaluationMapper;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class EvaluationService {
    private final EvaluationMapper mapper;
    public EvaluationService(EvaluationMapper mapper) { this.mapper = mapper; }
    public List<Item> writtenBy(String employeeId) { return mapper.writtenBy(employeeId); }

    /** B가 프로젝트 행을 잠근 상태에서 발주처 변경 가능 여부를 검사한다. */
    public boolean hasCustomerEvaluationOutsideCustomer(String projectId, long customerId) {
        return mapper.countCustomerEvaluationOutsideCustomer(projectId, customerId) > 0;
    }

    public Results results(String employeeId, String projectId, String type, String viewerId) {
        if (employeeId == null && projectId == null) throw new BusinessException(ErrorCode.INVALID_INPUT);
        if ((employeeId != null && mapper.countEmployee(employeeId) == 0)
                || (projectId != null && mapper.countProject(projectId) == 0)) {
            throw new BusinessException(ErrorCode.NOT_FOUND);
        }
        return new Results(mapper.averages(employeeId, projectId, type, viewerId),
                mapper.results(employeeId, projectId, type, viewerId));
    }

    /** 경영진의 평가 삭제. 조회에서 숨기는 본인 평가(SER-007)는 삭제 대상에서도 빼고, 없으면 404 */
    @Transactional
    public void delete(long evaluationId, String viewerId) {
        if (mapper.deleteById(evaluationId, viewerId) == 0) throw new BusinessException(ErrorCode.NOT_FOUND);
    }

    /** B 담당의 프로젝트 변경 검증에서 호출하는 내부 메서드. 외부 API로 공개하지 않는다. */
    public boolean existsByProject(String projectId) {
        if (projectId == null || !projectId.matches("P[0-9]{7}"))
            throw new BusinessException(ErrorCode.INVALID_INPUT);
        return mapper.countByProject(projectId) > 0;
    }
}
