package com.prampt.common.security;

import java.util.Base64;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 주민등록번호 암호화 키 (A-공통3, SER-008).
 * application.yml의 app.crypto 아래 값을 읽습니다. 두 키 모두 Base64로 인코딩한 32바이트(256비트)입니다.
 * 키를 바꾸면 이미 저장된 RRN_Encrypted / RRN_Hash 와 시드 데이터를 모두 다시 만들어야 합니다.
 */
@ConfigurationProperties(prefix = "app.crypto")
public record CryptoProperties(String aesKey, String hmacKey) {

    public CryptoProperties {
        aesKey = requireKey("app.crypto.aes-key", aesKey);
        hmacKey = requireKey("app.crypto.hmac-key", hmacKey);
    }

    byte[] aesKeyBytes() { return Base64.getDecoder().decode(aesKey); }
    byte[] hmacKeyBytes() { return Base64.getDecoder().decode(hmacKey); }

    private static String requireKey(String name, String value) {
        if (value == null || value.isBlank()) {
            throw new IllegalStateException(name + " 설정이 없습니다.");
        }
        byte[] bytes;
        try {
            bytes = Base64.getDecoder().decode(value.trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalStateException(name + " 는 Base64 문자열이어야 합니다.");
        }
        if (bytes.length != 32) {
            throw new IllegalStateException(name + " 는 32바이트(256비트) 키여야 합니다. 현재 " + bytes.length + "바이트");
        }
        return value.trim();
    }
}
