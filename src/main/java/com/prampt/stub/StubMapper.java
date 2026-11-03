package com.prampt.stub;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** 임시 구현 전용. C의 테이블을 직접 다루므로 실제 구현이 나오면 함께 지웁니다. (A 부분은 실제 구현으로 교체됨) */
@Mapper
public interface StubMapper {
    boolean existsEvaluation(@Param("projectId") String projectId);
}
