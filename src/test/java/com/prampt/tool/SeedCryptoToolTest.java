package com.prampt.tool;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.common.security.CryptoProperties;
import com.prampt.common.security.RrnCipher;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-공통7 시드 도구 단위 테스트. */
class SeedCryptoToolTest {
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
    private final RrnCipher cipher = new RrnCipher(new CryptoProperties(
        "Q+DEiIsdg68IkeED5FSKv8GbS0JBd2FphYnavLoJNJI=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8="));
    private final SeedCryptoTool tool = new SeedCryptoTool(encoder, cipher);

    @Test void convertsRowsWithSameKeysAsServer() {
        List<String> out = tool.convert(List.of(
            "email,rrn,password",
            "# comment",
            "Manager01@Prampt.co.kr,800101-1000001,Admin123!",
            "",
            "dev2301@prampt.co.kr,9503122000002,Pass,word1"));
        assertEquals(3, out.size());
        assertEquals("email,passwordHash,rrnEncrypted,rrnHash", out.get(0));

        String[] manager = out.get(1).split(",");
        assertEquals("manager01@prampt.co.kr", manager[0], "이메일은 소문자로 정리");
        assertTrue(encoder.matches("Admin123!", manager[1]));
        assertEquals("8001011000001", cipher.decrypt(manager[2]));
        assertEquals(cipher.hash("8001011000001"), manager[3]);

        String[] dev = out.get(2).split(",");
        assertTrue(encoder.matches("Pass,word1", dev[1]), "비밀번호의 쉼표 허용");
    }

    @Test void rejectsBadRowsWithLineNumber() {
        assertMessage("3번째 줄", List.of("h", "a@prampt.co.kr,800101-1000001,Admin123!", "a@prampt.co.kr,800101-1000002,Admin123!"));
        assertMessage("이메일 중복", List.of("h", "a@prampt.co.kr,800101-1000001,Admin123!", "A@Prampt.co.kr,800101-1000002,Admin123!"));
        assertMessage("주민등록번호 중복", List.of("h", "a@prampt.co.kr,800101-1000001,Admin123!", "b@prampt.co.kr,8001011000001,Admin123!"));
        assertMessage("비밀번호 형식", List.of("h", "a@prampt.co.kr,800101-1000001,weak"));
        assertMessage("이메일 형식", List.of("h", "admin01,800101-1000001,Admin123!"));
        assertMessage("주민등록번호 형식", List.of("h", "a@prampt.co.kr,800101-100,Admin123!"));
        assertMessage("세 칸", List.of("h", "a@prampt.co.kr,800101-1000001"));
    }

    private void assertMessage(String expected, List<String> lines) {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class, () -> tool.convert(lines));
        assertTrue(e.getMessage().contains(expected), e.getMessage());
    }
}
