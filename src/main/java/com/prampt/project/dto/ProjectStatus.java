package com.prampt.project.dto;

/** 프로젝트 진행 상태. 저장하지 않고 착수·종료·중단일자로 계산합니다 (AS-22). */
public enum ProjectStatus {
    PLANNED("예정"), IN_PROGRESS("수행 중"), COMPLETED("종료"), SUSPENDED("중단");

    private final String label;
    ProjectStatus(String label) { this.label = label; }
    public String label() { return label; }
}
