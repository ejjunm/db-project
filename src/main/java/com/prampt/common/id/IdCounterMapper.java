package com.prampt.common.id;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** IdCounter 테이블 (쓰기 담당 A). SQL은 resources/mapper/id/IdCounterMapper.xml */
@Mapper
public interface IdCounterMapper {
    /** 행을 잠그고 LastNo 반환. 행이 없으면 null. */
    Integer lockLastNo(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
    int insert(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
    int increase(@Param("counterType") String counterType, @Param("counterYear") int counterYear);
}
