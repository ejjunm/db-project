/**
 * B 프로젝트 (B-01 ~ B-08). 쓰기 담당 테이블: Project
 * 투입·참여는 com.prampt.assignment 에 있습니다. 의존 방향은 assignment → project 한쪽입니다.
 * (프로젝트 등록 취소·중단처럼 프로젝트 단위로 투입을 정리하는 SQL은 ProjectMapper에 둡니다.)
 *
 * DB가 필요한 빈은 {@code @Profile("oracle")}로 한정합니다. 기본 프로필(common)은 DataSource를 빼고
 * 공통 기능만 확인하므로, 이 빈들이 올라가면 매퍼를 찾지 못해 공통 테스트가 깨지기 때문입니다.
 * 팀에서 기본 프로필을 정리하면 이 어노테이션은 지워도 됩니다.
 */
package com.prampt.project;
