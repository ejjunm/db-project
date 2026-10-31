package com.prampt.common.security;

import com.prampt.common.BusinessException;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.regex.Pattern;
import org.springframework.http.HttpStatus;

/**
 * 비밀번호 형식 (A-공통3, SER-002): 영문·숫자·특수문자를 각각 1자 이상 포함한 8자 이상.
 * 저장은 {@link SecurityConfig}의 BCrypt PasswordEncoder로 합니다.
 */
public final class PasswordPolicy {
    public static final String CODE = "SER-002";
    public static final int MIN_LENGTH = 8;
    /** BCrypt는 72바이트까지만 반영하므로 그보다 짧게 제한합니다. */
    public static final int MAX_LENGTH = 64;

    private static final String LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz";
    private static final String DIGITS = "23456789";
    private static final String SPECIALS = "!@#$%^&*";
    private static final Pattern LETTER = Pattern.compile("[A-Za-z]");
    private static final Pattern DIGIT = Pattern.compile("[0-9]");
    private static final Pattern SPECIAL = Pattern.compile("[^A-Za-z0-9\\s]");
    private static final Pattern WHITESPACE = Pattern.compile("\\s");
    private static final SecureRandom RANDOM = new SecureRandom();

    private PasswordPolicy() {}

    public static boolean isValid(String password) {
        return password != null
            && password.length() >= MIN_LENGTH
            && password.length() <= MAX_LENGTH
            && !WHITESPACE.matcher(password).find()
            && LETTER.matcher(password).find()
            && DIGIT.matcher(password).find()
            && SPECIAL.matcher(password).find();
    }

    /** 형식이 틀리면 400 SER-002. A-01 회원가입, A-07 비밀번호 변경에서 호출. */
    public static void validate(String password) {
        if (!isValid(password)) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST,
                "비밀번호는 영문, 숫자, 특수문자를 모두 포함해 8~64자로 입력하세요. (공백 불가)");
        }
    }

    /** A-17 비밀번호 초기화용 임시 비밀번호 (12자). 항상 SER-002를 만족하고, 헷갈리는 글자(0/O, 1/l/I)는 뺐습니다. */
    public static String generateTemporary() {
        List<Character> chars = new ArrayList<>();
        chars.add(pick(LETTERS));
        chars.add(pick(DIGITS));
        chars.add(pick(SPECIALS));
        String all = LETTERS + DIGITS + SPECIALS;
        while (chars.size() < 12) chars.add(pick(all));
        Collections.shuffle(chars, RANDOM);
        StringBuilder sb = new StringBuilder();
        chars.forEach(sb::append);
        return sb.toString();
    }

    private static char pick(String source) {
        return source.charAt(RANDOM.nextInt(source.length()));
    }
}
