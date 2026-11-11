package com.prampt.history.mapper;

import com.prampt.history.dto.IncentiveDtos.*;
import java.time.LocalDate;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface IncentiveMapper {
    List<Row> assignments(@Param("from") LocalDate from, @Param("to") LocalDate to, @Param("today") LocalDate today);
    List<AverageRow> averages(@Param("from") LocalDate from, @Param("to") LocalDate to, @Param("viewerId") String viewerId);
}
