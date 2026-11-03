package com.prampt.history.mapper;

import org.apache.ibatis.annotations.Mapper;
import com.prampt.history.dto.HistoryDto;
import java.time.LocalDate;
import java.util.List;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface HistoryMapper {
    int countEmployee(@Param("employeeId") String employeeId);
    List<HistoryDto> byEmployee(@Param("employeeId") String employeeId);
    List<HistoryDto> onDate(@Param("date") LocalDate date);
}
