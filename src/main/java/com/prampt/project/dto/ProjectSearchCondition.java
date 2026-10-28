package com.prampt.project.dto;

/** B-01 검색 조건. 모두 선택 입력입니다. */
public record ProjectSearchCondition(ProjectStatus status, Long customerId, String keyword) {}
