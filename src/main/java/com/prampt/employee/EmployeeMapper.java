package com.prampt.employee;

import com.prampt.employee.dto.LoginAccount;
import com.prampt.stub.EmployeeRules.AssignableEmployee;
import java.time.LocalDate;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** Employee 테이블 (쓰기 담당 A). SQL은 resources/mapper/employee/EmployeeMapper.xml */
@Mapper
public interface EmployeeMapper {
    // A-01 회원가입, A-02 이메일 중복 확인
    boolean existsLoginId(@Param("loginId") String loginId);
    int insert(@Param("employeeId") String employeeId,
               @Param("loginId") String loginId,
               @Param("password") String passwordHash,
               @Param("employeeName") String employeeName,
               @Param("rrnEncrypted") String rrnEncrypted,
               @Param("rrnHash") String rrnHash,
               @Param("finalEducation") String finalEducation,
               @Param("hireDate") LocalDate hireDate,
               @Param("jobGroup") String jobGroup);

    // A-03 로그인
    LoginAccount findLoginAccount(@Param("loginId") String loginId);

    // 서로 호출하는 메서드 #1 (B-10 투입 등록), #9 (C-12 평가 등록)
    AssignableEmployee findAssignable(@Param("employeeId") String employeeId);
    String findEmploymentStatus(@Param("employeeId") String employeeId);
}
