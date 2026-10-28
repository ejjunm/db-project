package com.prampt.stub;

import com.prampt.stub.EmployeeRules.AssignableEmployee;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** 임시 구현 전용. A·C의 테이블을 직접 다루므로 실제 구현이 나오면 함께 지웁니다. */
@Mapper
public interface StubMapper {
    Integer lockCounter(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
    int insertCounter(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
    int increaseCounter(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
    AssignableEmployee findAssignableEmployee(@Param("employeeId") String employeeId);
    boolean existsEvaluation(@Param("projectId") String projectId);
}
