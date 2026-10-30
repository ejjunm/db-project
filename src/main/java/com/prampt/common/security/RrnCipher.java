package com.prampt.common.security;

import com.prampt.common.BusinessException;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import javax.crypto.Cipher;
import javax.crypto.Mac;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/**
 * 주민등록번호 보안 유틸 (A-공통3, SER-008, DAR-002).
 *
 * <ul>
 *   <li>{@link #normalize}: 입력 검사. 하이픈 유무와 관계없이 숫자 13자리로 맞춤</li>
 *   <li>{@link #encrypt} / {@link #decrypt}: AES-256-GCM. RRN_Encrypted 컬럼에 저장 (Base64 56자)</li>
 *   <li>{@link #hash}: HMAC-SHA256. RRN_Hash 컬럼(UNIQUE)에 저장해 중복 확인 (16진수 64자)</li>
 *   <li>{@link #mask}: 응답용 마스킹 (900101-1******)</li>
 * </ul>
 *
 * 암호문은 매번 다른 IV를 쓰므로 같은 주민번호라도 값이 달라집니다. 그래서 중복 확인과 검색은 반드시 hash로 합니다.
 * 복호화한 값은 서버 밖으로 보내지 않습니다 (공통 약속).
 */
@Component
public class RrnCipher {
    public static final String INVALID_RRN_CODE = "DAR-002";

    private static final String AES = "AES";
    private static final String TRANSFORMATION = "AES/GCM/NoPadding";
    private static final String HMAC = "HmacSHA256";
    private static final int IV_BYTES = 12;
    private static final int TAG_BITS = 128;

    private final SecretKeySpec aesKey;
    private final SecretKeySpec hmacKey;
    private final SecureRandom random = new SecureRandom();

    public RrnCipher(CryptoProperties properties) {
        this.aesKey = new SecretKeySpec(properties.aesKeyBytes(), AES);
        this.hmacKey = new SecretKeySpec(properties.hmacKeyBytes(), HMAC);
    }

    /** "900101-1234567" 또는 "9001011234567" → "9001011234567". 형식이 틀리면 400 (DAR-002). */
    public static String normalize(String rrn) {
        String digits = rrn == null ? "" : rrn.trim().replace("-", "");
        if (!digits.matches("\\d{13}")) {
            throw new BusinessException(INVALID_RRN_CODE, HttpStatus.BAD_REQUEST, "주민등록번호는 숫자 13자리로 입력하세요.");
        }
        return digits;
    }

    /** 응답용 마스킹: 앞 7자리(생년월일 + 성별)만 보이고 뒤 6자리는 *. */
    public static String mask(String rrn) {
        String digits = normalize(rrn);
        return digits.substring(0, 6) + "-" + digits.charAt(6) + "******";
    }

    /** RRN_Encrypted에 저장할 값. Base64(IV 12바이트 + 암호문 13바이트 + 태그 16바이트) = 56자. */
    public String encrypt(String rrn) {
        String digits = normalize(rrn);
        try {
            byte[] iv = new byte[IV_BYTES];
            random.nextBytes(iv);
            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.ENCRYPT_MODE, aesKey, new GCMParameterSpec(TAG_BITS, iv));
            byte[] encrypted = cipher.doFinal(digits.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(
                ByteBuffer.allocate(iv.length + encrypted.length).put(iv).put(encrypted).array());
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("주민등록번호 암호화 실패", e);
        }
    }

    /** RRN_Encrypted → 숫자 13자리. 키가 다르거나 값이 손상되면 예외 (500). 마스킹과 주민번호 변경 비교에만 사용. */
    public String decrypt(String encrypted) {
        try {
            byte[] all = Base64.getDecoder().decode(encrypted);
            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.DECRYPT_MODE, aesKey, new GCMParameterSpec(TAG_BITS, all, 0, IV_BYTES));
            byte[] plain = cipher.doFinal(all, IV_BYTES, all.length - IV_BYTES);
            return new String(plain, StandardCharsets.UTF_8);
        } catch (GeneralSecurityException | IllegalArgumentException e) {
            throw new IllegalStateException("주민등록번호 복호화 실패 (키가 바뀌었거나 값이 손상됨)", e);
        }
    }

    /** RRN_Hash에 저장할 값. 같은 주민번호는 항상 같은 값 → UNIQUE 제약으로 중복 확인 (16진수 소문자 64자). */
    public String hash(String rrn) {
        String digits = normalize(rrn);
        try {
            Mac mac = Mac.getInstance(HMAC);
            mac.init(hmacKey);
            return HexFormat.of().formatHex(mac.doFinal(digits.getBytes(StandardCharsets.UTF_8)));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("주민등록번호 해시 실패", e);
        }
    }

    /** DB에 저장된 암호문을 바로 마스킹 값으로. A-05, A-13, A-14 응답에서 사용. */
    public String maskEncrypted(String encrypted) {
        return mask(decrypt(encrypted));
    }
}
