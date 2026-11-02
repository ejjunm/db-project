package com.prampt.policy;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.auth.dto.SignupRequest;
import com.prampt.career.CareerPolicy;
import com.prampt.career.CareerPolicy.Period;
import com.prampt.common.BusinessException;
import com.prampt.common.code.CodeValues;
import com.prampt.employee.EmployeeIdPolicy;
import com.prampt.employee.dto.HrUpdateRequest;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

/** DB 없이 검사하는 입력 규칙 단위 테스트 (직원번호, 경력, 회원가입·인사정보 요청). */
class InputPolicyTest {
    private static final LocalDate HIRE = LocalDate.of(2026, 3, 2);

    private static Period p(Long id, String start, String end) {
        return new Period(id, LocalDate.parse(start), LocalDate.parse(end));
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void employeeIdFollowsRule() {
        assertEquals("20260001", EmployeeIdPolicy.validate(" 20260001 ", HIRE));
        for (String bad : new String[]{null, "", "2026001", "202600001", "2026A001", "20260000"}) {
            expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> EmployeeIdPolicy.validate(bad, HIRE));
        }
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> EmployeeIdPolicy.validate("20250001", HIRE));
    }

    @Test void careerDates() {
        CareerPolicy.validate(p(null, "2020-01-01", "2026-03-01"), HIRE, List.of());
        expect("DAR-003", HttpStatus.BAD_REQUEST, () -> CareerPolicy.validate(p(null, "2021-01-01", "2020-01-01"), HIRE, List.of()));
        expect("DAR-003", HttpStatus.CONFLICT, () -> CareerPolicy.validate(p(null, "2020-01-01", "2026-03-02"), HIRE, List.of()));
        expect("DAR-003", HttpStatus.BAD_REQUEST, () -> CareerPolicy.validate(new Period(null, null, null), HIRE, List.of()));
    }

    @Test void careerOverlap() {
        List<Period> mine = List.of(p(1L, "2018-01-01", "2019-12-31"), p(2L, "2020-06-01", "2021-05-31"));
        CareerPolicy.validate(p(null, "2020-01-01", "2020-05-31"), HIRE, mine);                 // 사이 빈 기간
        expect("DAR-003", HttpStatus.CONFLICT, () -> CareerPolicy.validate(p(null, "2019-12-31", "2020-01-10"), HIRE, mine)); // 끝 날 겹침
        expect("DAR-003", HttpStatus.CONFLICT, () -> CareerPolicy.validate(p(null, "2017-01-01", "2022-01-01"), HIRE, mine)); // 감쌈
        CareerPolicy.validate(p(2L, "2020-05-01", "2021-06-30"), HIRE, mine);                  // 수정: 자기 행 제외
        expect("DAR-003", HttpStatus.CONFLICT, () -> CareerPolicy.validate(p(2L, "2019-06-01", "2021-05-31"), HIRE, mine));
    }

    @Test void newHireDateMustBeAfterCareers() {
        List<Period> mine = List.of(p(1L, "2018-01-01", "2019-12-31"));
        CareerPolicy.validateNewHireDate(LocalDate.parse("2020-01-01"), mine);
        expect("DAR-003", HttpStatus.CONFLICT, () -> CareerPolicy.validateNewHireDate(LocalDate.parse("2019-12-31"), mine));
    }

    private static SignupRequest signup(String email, String pw, String id, String rrn) {
        return new SignupRequest(email, pw, id, " 김철수 ", rrn, "학사", HIRE, "개발");
    }

    @Test void signupCheckedNormalizes() {
        SignupRequest r = signup(" Kim@Prampt.co.kr ", "Abcd123!", "20260001", "900101-1234567").checked();
        assertEquals("kim@prampt.co.kr", r.loginId());
        assertEquals("9001011234567", r.rrn());
        assertEquals("김철수", r.employeeName());
        assertEquals("20260001", r.employeeId());
    }

    @Test void signupCheckedRejects() {
        expect("DAR-001", HttpStatus.BAD_REQUEST, () -> signup("kim", "Abcd123!", "20260001", "9001011234567").checked());
        expect("SER-002", HttpStatus.BAD_REQUEST, () -> signup("k@a.com", "abcd1234", "20260001", "9001011234567").checked());
        expect("DAR-002", HttpStatus.BAD_REQUEST, () -> signup("k@a.com", "Abcd123!", "20260001", "900101-123").checked());
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> signup("k@a.com", "Abcd123!", "20250001", "9001011234567").checked());
    }

    @Test void codeValuesMatchDbDefinition() {
        assertTrue("고졸 이하".matches(CodeValues.FINAL_EDUCATION));
        assertFalse("고졸".matches(CodeValues.FINAL_EDUCATION));
        assertTrue("특급".matches(CodeValues.TECH_GRADE));
        assertFalse("최고급".matches(CodeValues.TECH_GRADE));
        assertTrue("연구개발".matches(CodeValues.JOB_GROUP));
    }

    @Test void hrUpdateChecked() {
        expect("SER-005", HttpStatus.BAD_REQUEST, () -> new HrUpdateRequest(null, null, null, null).checked());
        assertEquals("9001011234567", new HrUpdateRequest(null, "900101-1234567", null, null).checked().rrn());
        assertNull(new HrUpdateRequest("고급", null, null, null).checked().rrn());
    }
}
