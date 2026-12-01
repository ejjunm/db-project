package com.prampt.common.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.Locale;

/**
 * 회원가입 초대 코드 (A-01, A-19). 인사가 직원을 등록·재발급할 때 만들고, 직원은 직원번호와 이 코드로 가입합니다.
 * 주민등록번호를 웹 가입 화면에서 받지 않기 위한 방식 (주민번호는 법령 근거가 있는 인사 등록에서만 수집).
 *
 * 8자리(헷갈리는 0/O, 1/I 제외 32글자) = 32^8 ≈ 1조 가지라 무작위 대입이 어렵고, 원문 대신 SHA-256만 저장합니다
 * (bcrypt가 필요한 사람이 고른 비밀번호와 달리 충분히 무작위라 빠른 해시로 충분).
 */
public final class InviteCode {
    /** 발급일부터 이 기간 안에 가입해야 함. 지나면 인사가 재발급 */
    public static final int VALID_DAYS = 14;
    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final SecureRandom RANDOM = new SecureRandom();

    private InviteCode() {}

    /** 화면 표시용 형식 XXXX-XXXX */
    public static String generate() {
        StringBuilder sb = new StringBuilder(9);
        for (int i = 0; i < 8; i++) {
            if (i == 4) sb.append('-');
            sb.append(ALPHABET.charAt(RANDOM.nextInt(ALPHABET.length())));
        }
        return sb.toString();
    }

    /** 대소문자·하이픈·공백은 무시하고 비교 (전화로 불러 줘도 입력하기 쉽게) */
    public static String normalize(String code) {
        return code == null ? "" : code.replaceAll("[\\s-]", "").toUpperCase(Locale.ROOT);
    }

    public static String hash(String code) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(normalize(code).getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    /** 시간 차로 일치 여부가 드러나지 않게 비교. 저장된 해시가 없으면(발급 안 됨) 항상 false */
    public static boolean matches(String code, String storedHash) {
        if (storedHash == null || normalize(code).isEmpty()) return false;
        return MessageDigest.isEqual(hash(code).getBytes(StandardCharsets.UTF_8), storedHash.getBytes(StandardCharsets.UTF_8));
    }
}
