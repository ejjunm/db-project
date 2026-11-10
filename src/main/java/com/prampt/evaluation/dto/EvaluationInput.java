package com.prampt.evaluation.dto;

import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;

/** 평가자·입력자·평가일은 요청으로 받지 않고 서버에서 정한다. */
public record EvaluationInput(
        @NotNull @Pattern(regexp = CodeValues.EVALUATION_TYPE) String evaluationType,
        @NotNull @Pattern(regexp = "[0-9]{8}") String evaluateeEmployeeId,
        @Min(1) @Max(9999999999L) Long evaluatorContactId,
        @NotNull @DecimalMin("1") @DecimalMax("5") @Digits(integer = 1, fraction = 0) BigDecimal workScore,
        @Size(max = 1000) String workComment,
        @NotNull @DecimalMin("1") @DecimalMax("5") @Digits(integer = 1, fraction = 0) BigDecimal commScore,
        @Size(max = 1000) String commComment) {}
