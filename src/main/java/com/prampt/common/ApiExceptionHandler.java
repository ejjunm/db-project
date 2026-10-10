package com.prampt.common;

import java.sql.SQLException;
import java.util.ArrayDeque;
import java.util.Collections;
import java.util.IdentityHashMap;
import jakarta.validation.ConstraintViolationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.CannotGetJdbcConnectionException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

@RestControllerAdvice
public class ApiExceptionHandler extends ResponseEntityExceptionHandler {
    private static final Logger log = LoggerFactory.getLogger(ApiExceptionHandler.class);
    @ExceptionHandler(BusinessException.class)
    ResponseEntity<ApiErrorResponse> business(BusinessException e) {
        return ResponseEntity.status(e.status()).body(new ApiErrorResponse(e.code(), e.getMessage()));
    }

    // Spring MVC의 400/404/405/406/415 등 상태와 Allow 같은 헤더를 보존합니다.
    @Override
    protected ResponseEntity<Object> handleExceptionInternal(
        Exception ex, Object body, HttpHeaders headers, HttpStatusCode status, WebRequest request
    ) {
        if (status.is5xxServerError()) log.error("MVC processing failed", ex);
        HttpHeaders resultHeaders = new HttpHeaders();
        resultHeaders.putAll(headers);
        resultHeaders.setContentType(MediaType.APPLICATION_JSON);
        return super.handleExceptionInternal(ex, ApiErrorResponse.from(ErrorCode.forStatus(status)),
            resultHeaders, status, request);
    }

    @ExceptionHandler(ConstraintViolationException.class)
    ResponseEntity<ApiErrorResponse> constraint(ConstraintViolationException e) {
        return error(ErrorCode.INVALID_INPUT);
    }

    @ExceptionHandler(DataAccessException.class)
    ResponseEntity<ApiErrorResponse> database(DataAccessException e) {
        if (e instanceof CannotGetJdbcConnectionException) {
            log.error("Database connection unavailable (type={})", e.getClass().getSimpleName());
            return error(ErrorCode.SERVICE_UNAVAILABLE);
        }
        ErrorCode mapped = oracleConstraint(e);
        if (mapped != null) return error(mapped);
        if (e instanceof DuplicateKeyException) return error(ErrorCode.DB_DUPLICATE);
        log.error("Unmapped database failure (type={})", e.getClass().getSimpleName());
        return error(ErrorCode.DATABASE_ERROR);
    }

    private ErrorCode oracleConstraint(Throwable root) {
        var pending = new ArrayDeque<Throwable>();
        var visited = Collections.newSetFromMap(new IdentityHashMap<Throwable, Boolean>());
        pending.add(root);
        while (!pending.isEmpty()) {
            Throwable current = pending.removeFirst();
            if (!visited.add(current)) continue;
            if (current instanceof SQLException sql) {
                ErrorCode mapped = switch (sql.getErrorCode()) {
                    case 1 -> ErrorCode.DB_DUPLICATE;
                    case 2291 -> ErrorCode.DB_PARENT_NOT_FOUND;
                    case 2292 -> ErrorCode.DB_REFERENCED;
                    case 2290 -> ErrorCode.DB_CHECK;
                    default -> null;
                };
                if (mapped != null) return mapped;
                if (sql.getNextException() != null) pending.add(sql.getNextException());
            }
            if (current.getCause() != null) pending.add(current.getCause());
        }
        return null;
    }

    @ExceptionHandler(Exception.class)
    ResponseEntity<ApiErrorResponse> unexpected(Exception e) {
        log.error("Unexpected server failure", e);
        return error(ErrorCode.INTERNAL_ERROR);
    }

    private ResponseEntity<ApiErrorResponse> error(ErrorCode error) {
        return ResponseEntity.status(error.status()).body(ApiErrorResponse.from(error));
    }
}
