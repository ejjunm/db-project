package com.prampt.common.security;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.common.BusinessException;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-공통3 보안 유틸 단위 테스트. Spring 컨텍스트와 DB 없이 돌아갑니다. */
class SecurityUtilTest {
    private static final CryptoProperties KEYS = new CryptoProperties(
        "Q+DEiIsdg68IkeED5FSKv8GbS0JBd2FphYnavLoJNJI=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8=");
    private final RrnCipher cipher = new RrnCipher(KEYS);

    @Test void normalizeAcceptsHyphenOrNot() {
        assertEquals("9001011234567", RrnCipher.normalize("900101-1234567"));
        assertEquals("9001011234567", RrnCipher.normalize(" 9001011234567 "));
    }

    @Test void invalidRrnIs400Dar002() {
        for (String bad : new String[]{null, "", "900101-123456", "90010112345678", "900101-12345a7"}) {
            BusinessException e = assertThrows(BusinessException.class, () -> RrnCipher.normalize(bad));
            assertEquals("DAR-002", e.code());
            assertEquals(HttpStatus.BAD_REQUEST, e.status());
        }
    }

    @Test void encryptRoundTripsAndUsesRandomIv() {
        String a = cipher.encrypt("900101-1234567");
        String b = cipher.encrypt("9001011234567");
        assertNotEquals(a, b, "IV가 매번 달라야 함");
        assertEquals(56, a.length(), "RRN_Encrypted 컬럼 길이 기준");
        assertEquals("9001011234567", cipher.decrypt(a));
        assertEquals("9001011234567", cipher.decrypt(b));
    }

    @Test void decryptWithOtherKeyFails() {
        String enc = cipher.encrypt("9001011234567");
        RrnCipher other = new RrnCipher(new CryptoProperties(
            "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8="));
        assertThrows(IllegalStateException.class, () -> other.decrypt(enc));
    }

    @Test void hashIsDeterministic64Hex() {
        String h = cipher.hash("900101-1234567");
        assertEquals(h, cipher.hash("9001011234567"));
        assertNotEquals(h, cipher.hash("9001011234568"));
        assertTrue(h.matches("[0-9a-f]{64}"));
    }

    @Test void maskShowsFirstSevenDigits() {
        assertEquals("900101-1******", RrnCipher.mask("9001011234567"));
        assertEquals("900101-1******", cipher.maskEncrypted(cipher.encrypt("900101-1234567")));
    }

    @Test void badKeyFailsFast() {
        assertThrows(IllegalStateException.class, () -> new CryptoProperties("", "x"));
        assertThrows(IllegalStateException.class, () -> new CryptoProperties("c2hvcnQ=", KEYS.hmacKey()));
    }

    @Test void passwordPolicy() {
        assertTrue(PasswordPolicy.isValid("Abcd123!"));
        assertTrue(PasswordPolicy.isValid("abcdefg1_"));
        for (String bad : new String[]{null, "Ab1!", "abcdefgh", "abcd1234", "abcd!@#$", "12345678!", "Abcd 123!",
                "a1!" + "x".repeat(62)}) {
            assertFalse(PasswordPolicy.isValid(bad), String.valueOf(bad));
        }
        BusinessException e = assertThrows(BusinessException.class, () -> PasswordPolicy.validate("short"));
        assertEquals("SER-002", e.code());
        assertEquals(HttpStatus.BAD_REQUEST, e.status());
    }

    @Test void temporaryPasswordAlwaysValid() {
        for (int i = 0; i < 1000; i++) {
            String p = PasswordPolicy.generateTemporary();
            assertEquals(12, p.length());
            assertTrue(PasswordPolicy.isValid(p), p);
        }
    }

    @Test void emailPolicy() {
        assertEquals("kim@prampt.co.kr", EmailPolicy.normalize("  Kim@Prampt.CO.KR "));
        assertTrue(EmailPolicy.isValid("a.b+c@sub.example.com"));
        for (String bad : new String[]{null, "", "admin01", "a@b", "a@@b.com", "a b@c.com", "a@b.c",
                "x".repeat(95) + "@a.com"}) {
            assertFalse(EmailPolicy.isValid(bad), String.valueOf(bad));
        }
        BusinessException e = assertThrows(BusinessException.class, () -> EmailPolicy.normalize("admin01"));
        assertEquals("DAR-001", e.code());
        assertEquals(HttpStatus.BAD_REQUEST, e.status());
    }

    @Test void bcryptMatches() {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String saved = encoder.encode("Abcd123!");
        assertEquals(60, saved.length(), "Password 컬럼 길이 기준");
        assertTrue(encoder.matches("Abcd123!", saved));
        assertFalse(encoder.matches("Abcd123?", saved));
    }
}
