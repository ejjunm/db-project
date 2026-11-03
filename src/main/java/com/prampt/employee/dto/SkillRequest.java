package com.prampt.employee.dto;

import jakarta.validation.constraints.NotNull;

/** A-11 Skill 추가 */
public record SkillRequest(@NotNull Long skillId) {}
