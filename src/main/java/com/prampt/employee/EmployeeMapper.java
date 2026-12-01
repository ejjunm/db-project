package com.prampt.employee;

import com.prampt.common.auth.SessionUser;
import com.prampt.employee.dto.*;
import java.time.LocalDate;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** Employee 테이블 (쓰기 담당 A). SQL은 resources/mapper/employee/EmployeeMapper.xml */
@Mapper
public interface EmployeeMapper {
    // A-19 직원 등록 (인사가 사번·초대 코드 발급, 계정은 아직 없음)
    int insertRegistered(@Param("employeeId") String employeeId,
                         @Param("employeeName") String employeeName,
                         @Param("rrnEncrypted") String rrnEncrypted,
                         @Param("rrnHash") String rrnHash,
                         @Param("finalEducation") String finalEducation,
                         @Param("hireDate") LocalDate hireDate,
                         @Param("jobGroup") String jobGroup,
                         @Param("techGrade") String techGrade,
                         @Param("inviteCodeHash") String inviteCodeHash,
                         @Param("inviteExpiresAt") LocalDate inviteExpiresAt);
    // A-21 초대 코드 재발급 (가입 전 직원만). 바뀐 행 수
    int updateInvite(@Param("employeeId") String employeeId, @Param("inviteCodeHash") String inviteCodeHash,
                     @Param("inviteExpiresAt") LocalDate inviteExpiresAt);
    // A-20 등록 취소 (계정 미생성 직원만). 지운 행 수
    int deleteUnregistered(@Param("employeeId") String employeeId);

    // A-01 회원가입 (본인 확인 → 계정 연결), A-02 이메일 중복 확인
    boolean existsLoginId(@Param("loginId") String loginId);
    SignupTarget findSignupTarget(@Param("employeeId") String employeeId);
    /** 계정이 없는 재직 직원에게만 연결. 바뀐 행이 0이면 그사이 다른 요청이 먼저 가입한 것 */
    int activateAccount(@Param("employeeId") String employeeId, @Param("loginId") String loginId,
                        @Param("password") String passwordHash);

    // A-03 로그인
    LoginAccount findLoginAccount(@Param("loginId") String loginId);
    // 로그인 세션 확인 (A-공통1). 퇴직했거나 없는 직원이면 null
    SessionUser findActiveSessionUser(@Param("employeeId") String employeeId);

    // 서로 호출하는 메서드 #1 (B-10 투입 등록), #9 (C-12 평가 등록)
    AssignableEmployee findAssignable(@Param("employeeId") String employeeId);
    String findEmploymentStatus(@Param("employeeId") String employeeId);

    // 조회 (A-05, A-13, A-14). today는 총 경력 계산 기준일 (A-공통5)
    EmployeeRow findRow(@Param("employeeId") String employeeId, @Param("today") LocalDate today);
    List<EmployeeRow> search(@Param("cond") EmployeeSearchCondition cond, @Param("today") LocalDate today);
    List<SkillItem> findSkills(@Param("employeeId") String employeeId);
    EmployeeLock lockForUpdate(@Param("employeeId") String employeeId);

    // 수정 (A-06, A-07, A-15~A-18). 모두 UpdatedAt 갱신 (A-공통6)
    int updateMe(@Param("employeeId") String employeeId, @Param("employeeName") String employeeName,
                 @Param("finalEducation") String finalEducation);
    int updatePassword(@Param("employeeId") String employeeId, @Param("password") String passwordHash);
    int updateHr(@Param("employeeId") String employeeId, @Param("techGrade") String techGrade,
                 @Param("rrnEncrypted") String rrnEncrypted, @Param("rrnHash") String rrnHash,
                 @Param("hireDate") LocalDate hireDate, @Param("jobGroup") String jobGroup);
    int updateAuthLevel(@Param("employeeId") String employeeId, @Param("authLevel") String authLevel);
    int updateStatus(@Param("employeeId") String employeeId, @Param("employmentStatus") String employmentStatus);

    // 보유 기술 (A-11, A-12)
    int insertSkill(@Param("employeeId") String employeeId, @Param("skillId") long skillId);
    int deleteSkill(@Param("employeeId") String employeeId, @Param("skillId") long skillId);
    /** 본인이 요청한 검토중 기술을 아무도 갖고 있지 않으면 삭제 (요청 철회) */
    int deleteWithdrawnRequest(@Param("employeeId") String employeeId, @Param("skillId") long skillId);
}
