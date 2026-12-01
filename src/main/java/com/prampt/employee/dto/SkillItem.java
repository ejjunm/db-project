package com.prampt.employee.dto;

/** 보유 기술. status = 승인 / 검토중 (본인이 요청해 인사 검토를 기다리는 기술) */
public record SkillItem(Long skillId, String skillName, String category, String status) {}
