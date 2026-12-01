package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.common.BusinessException;
import com.prampt.common.security.CryptoProperties;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.*;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-05·06·07·11·12 서비스 로직 */
class MeServiceTest {
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);
    private final RrnCipher cipher = new RrnCipher(new CryptoProperties(
        "Q+DEiIsdg68IkeED5FSKv8GbS0JBd2FphYnavLoJNJI=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8="));
    private final FakeEmployeeMapper mapper = new FakeEmployeeMapper();
    private final Clock clock = Clock.fixed(Instant.parse("2026-11-05T00:00:00Z"), ZoneId.of("Asia/Seoul"));
    private final MeService service = new MeService(mapper, cipher, encoder, clock);

    MeServiceTest() {
        FakeEmployeeMapper.Emp me = mapper.add("20260005", "kim@prampt.co.kr", encoder.encode("Employee123!"),
            "개발", "일반직원", "재직", LocalDate.of(2026, 1, 5));
        me.rrnEncrypted = cipher.encrypt("9001011234567");
        me.skills.add(1L);
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void getMasksRrnAndShowsCareerAndSkills() {
        MeResponse me = service.get("20260005");
        assertEquals("900101-1******", me.rrn());
        assertEquals(27, me.totalCareerMonths().intValue());
        assertEquals("2년 3개월", me.totalCareer());
        assertEquals("Java", me.skills().get(0).skillName());
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.get("99999999"));
    }

    @Test void updateNameAndEducationOnly() {
        MeResponse me = service.update("20260005", new UpdateMeRequest(" 김새이름 ", "석사"));
        assertEquals("김새이름", me.employeeName());
        assertEquals("석사", me.finalEducation());
        assertEquals(1, mapper.employees.get("20260005").updates, "UpdatedAt 갱신");
    }

    @Test void changePassword() {
        service.changePassword("20260005", new ChangePasswordRequest("Employee123!", "NewPass1!"));
        assertTrue(encoder.matches("NewPass1!", mapper.employees.get("20260005").password));
        expect("SER-002", HttpStatus.BAD_REQUEST,
            () -> service.changePassword("20260005", new ChangePasswordRequest("Wrong123!", "Other123!")));
        expect("SER-002", HttpStatus.BAD_REQUEST,
            () -> service.changePassword("20260005", new ChangePasswordRequest("NewPass1!", "weak")));
    }

    @Test void skills() {
        service.addSkill("20260005", 2L);
        assertTrue(mapper.employees.get("20260005").skills.contains(2L));
        expect("SFR-002-03", HttpStatus.CONFLICT, () -> service.addSkill("20260005", 2L));
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.addSkill("20260005", 99L));
        // 다른 직원(20260002)이 요청해 검토중인 기술은 목록에 없는 것과 같음
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.addSkill("20260005", 3L));
        service.removeSkill("20260005", 2L);
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.removeSkill("20260005", 2L));
        assertTrue(mapper.skillCatalog.containsKey(2L), "승인된 기술은 그대로");
    }

    @Test void removingOwnUnusedRequestWithdrawsIt() {
        // 3번은 20260002가 요청한 검토중 기술. 요청자가 빼면 보유자가 없어 요청도 철회
        mapper.add("20260002", "req@prampt.co.kr", "x", "마케팅", "일반직원", "재직", java.time.LocalDate.of(2026, 1, 5))
            .skills.add(3L);
        service.removeSkill("20260002", 3L);
        assertFalse(mapper.skillCatalog.containsKey(3L));
    }
}
