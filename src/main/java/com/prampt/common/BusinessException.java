package com.prampt.common;

import org.springframework.http.HttpStatus;

public class BusinessException extends RuntimeException {
    private final String code;
    private final HttpStatus status;
    public BusinessException(ErrorCode error) {
        this(error.name(), error.status(), error.message());
    }
    public BusinessException(String code, HttpStatus status, String message) {
        super(message); this.code = code; this.status = status;
    }
    public String code() { return code; }
    public HttpStatus status() { return status; }
}
