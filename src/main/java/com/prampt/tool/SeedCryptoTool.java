package com.prampt.tool;

import com.prampt.common.security.EmailPolicy;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * 시드용 암호화 값 생성 도구 (A-공통7, DAR-019).
 * 02_insert_data.sql에 넣을 Password(bcrypt), RRN_Encrypted(AES), RRN_Hash(HMAC)는 SQL로 만들 수 없어서
 * 서버와 같은 키·방식으로 이 도구가 만들어 줍니다.
 *
 * 입력 CSV (UTF-8, 첫 줄은 헤더):
 *   email,rrn,password
 *   manager01@prampt.co.kr,800101-1234567,Admin123!
 *   (password는 마지막 칸이라 쉼표가 들어가도 됩니다)
 *
 * 출력 CSV:
 *   email,passwordHash,rrnEncrypted,rrnHash
 * (email은 소문자로 정리돼 나옵니다. INSERT에는 이 값을 그대로 쓰세요.
 *  직원번호는 회원가입 때 입력하는 방식이라 이 도구와 관계없이 시드 SQL에 직접 적습니다.)
 *
 * 실행 (프로젝트 루트에서):
 *   mvn spring-boot:run -Dspring-boot.run.profiles=seed-tool \
 *     -Dspring-boot.run.arguments="--in=database/seed/seed-employees.csv --out=database/seed/seed-employees-crypto.csv"
 * IntelliJ: PramptApplication 실행 구성에서 Active profiles = seed-tool, Program arguments = --in=... --out=...
 */
@Component
@Profile("seed-tool")
public class SeedCryptoTool implements ApplicationRunner {
    private final PasswordEncoder passwordEncoder;
    private final RrnCipher rrnCipher;

    public SeedCryptoTool(PasswordEncoder passwordEncoder, RrnCipher rrnCipher) {
        this.passwordEncoder = passwordEncoder;
        this.rrnCipher = rrnCipher;
    }

    @Override
    public void run(ApplicationArguments args) throws IOException {
        Path in = Path.of(single(args, "in"));
        Path out = Path.of(single(args, "out"));
        List<String> result = convert(Files.readAllLines(in, StandardCharsets.UTF_8));
        if (out.getParent() != null) Files.createDirectories(out.getParent());
        Files.write(out, result, StandardCharsets.UTF_8);
        System.out.printf("[seed-tool] %d명 변환 완료 → %s%n", result.size() - 1, out.toAbsolutePath());
    }

    /** 입력 줄(헤더 포함) → 출력 줄(헤더 포함). 형식이 틀린 줄이 있으면 줄 번호와 함께 중단합니다. */
    List<String> convert(List<String> lines) {
        List<String> out = new ArrayList<>();
        out.add("email,passwordHash,rrnEncrypted,rrnHash");
        Set<String> emails = new HashSet<>();
        Set<String> rrnHashes = new HashSet<>();
        for (int i = 1; i < lines.size(); i++) {
            String line = lines.get(i).strip();
            if (line.isEmpty() || line.startsWith("#")) continue;
            int lineNo = i + 1;
            String[] cols = line.split(",", 3);
            if (cols.length < 3) fail(lineNo, "email,rrn,password 세 칸이 필요합니다");
            String rawEmail = cols[0].strip();
            String rrn = cols[1].strip();
            String password = cols[2];

            if (!EmailPolicy.isValid(rawEmail)) fail(lineNo, "이메일 형식 오류 (DAR-001): " + rawEmail);
            String email = EmailPolicy.normalize(rawEmail);
            if (!emails.add(email)) fail(lineNo, "이메일 중복: " + email);
            if (!PasswordPolicy.isValid(password)) fail(lineNo, "비밀번호 형식 오류 (SER-002): " + email);
            String rrnHash;
            try {
                rrnHash = rrnCipher.hash(rrn);
            } catch (RuntimeException e) {
                throw new IllegalArgumentException(lineNo + "번째 줄: 주민등록번호 형식 오류 (숫자 13자리, DAR-002): " + email, e);
            }
            if (!rrnHashes.add(rrnHash)) fail(lineNo, "주민등록번호 중복: " + email);

            out.add(String.join(",", email, passwordEncoder.encode(password), rrnCipher.encrypt(rrn), rrnHash));
        }
        return out;
    }

    private static void fail(int lineNo, String message) {
        throw new IllegalArgumentException(lineNo + "번째 줄: " + message);
    }

    private static String single(ApplicationArguments args, String name) {
        List<String> values = args.getOptionValues(name);
        if (values == null || values.size() != 1 || values.get(0).isBlank()) {
            throw new IllegalArgumentException("--" + name + "=경로 를 하나 지정하세요.");
        }
        return values.get(0);
    }
}
