package com.prampt.common;

import java.net.URI;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

/** 성공 본문을 감싸지 않습니다. DTO나 List가 그대로 JSON이 됩니다. */
public final class ApiResponses {
    private ApiResponses() {}
    public static <T> ResponseEntity<T> ok(T data) { return ResponseEntity.ok(data); }
    /** body에는 해당 기능의 생성 ID DTO를 넣습니다. 예: Map.of("customerId", id). */
    public static <T> ResponseEntity<T> created(T body) {
        return ResponseEntity.status(HttpStatus.CREATED).body(body);
    }
    public static <T> ResponseEntity<T> created(URI location, T body) {
        return ResponseEntity.created(location).body(body);
    }
    public static ResponseEntity<Void> noContent() { return ResponseEntity.noContent().build(); }
}
