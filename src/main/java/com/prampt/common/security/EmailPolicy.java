package com.prampt.common.security;

import com.prampt.common.BusinessException;
import java.util.Locale;
import java.util.regex.Pattern;
import org.springframework.http.HttpStatus;

/**
 * 로그인 ID = 이메일 (팀 결정 2026-10-29, DAR-001 변경).
 * 저장·비교 전에 {@link #normalize}로 앞뒤 공백 제거 + 소문자 통일 → "Kim@A.com"과 "kim@a.com"을 같은 계정으로 봅니다.
 * A-01 회원가입, A-02 중복 확인, A-03 로그인, 시드 도구에서 같은 규칙을 씁니다.
 */
public final class EmailPolicy {
    public static final String CODE = "DAR-001";
    public static final int MAX_LENGTH = 100;

    private static final Pattern EMAIL =
        Pattern.compile("^[a-z0-9._%+-]+@[a-z0-9-]+(\\.[a-z0-9-]+)*\\.[a-z]{2,}$");

    private EmailPolicy() {}

    /** 형식에 맞으면 소문자로 정리한 값, 아니면 null. */
    private static String tryNormalize(String email) {
        if (email == null) return null;
        String value = email.strip().toLowerCase(Locale.ROOT);
        return value.length() <= MAX_LENGTH && EMAIL.matcher(value).matches() ? value : null;
    }

    public static boolean isValid(String email) {
        return tryNormalize(email) != null;
    }

    /** 형식이 틀리면 400 DAR-001. 맞으면 소문자로 정리한 이메일. */
    public static String normalize(String email) {
        String value = tryNormalize(email);
        if (value == null) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST, "이메일 형식으로 입력하세요. (100자 이내)");
        }
        return value;
    }
}
