/**
 * B 투입 (B-09 ~ B-12). 쓰기 담당 테이블: Participation, Assignment
 * 프로젝트 행 잠금(ProjectMapper.lockRow)과 ProjectRow는 com.prampt.project 것을 씁니다.
 * DB가 필요한 빈은 {@code @Profile("oracle")}로 한정합니다 (이유는 com.prampt.project 패키지 설명 참고).
 */
package com.prampt.assignment;
