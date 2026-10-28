package com.prampt.project.dto;

import java.util.List;
import java.util.Map;

/** statusCounts는 검색 조건과 관계없이 전체 프로젝트의 상태별 건수입니다 (SFR-003-04). */
public record ProjectListResponse(List<ProjectSummary> projects, Map<ProjectStatus, Integer> statusCounts) {}
