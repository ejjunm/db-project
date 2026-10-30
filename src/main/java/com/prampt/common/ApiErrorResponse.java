package com.prampt.common;

/** 팀 공통 오류 응답. SQL, 예외 클래스, 입력 원문은 응답에 포함하지 않습니다. */
public record ApiErrorResponse(String code, String message) {
    public static ApiErrorResponse from(ErrorCode error) {
        return new ApiErrorResponse(error.name(), error.message());
    }
}
