package com.prampt.career;

import com.prampt.career.dto.CareerItem;
import com.prampt.career.dto.CareerRequest;
import com.prampt.career.dto.NewCareer;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** Career 테이블 (쓰기 담당 A). SQL은 resources/mapper/career/CareerMapper.xml */
@Mapper
public interface CareerMapper {
    List<CareerItem> findByEmployee(@Param("employeeId") String employeeId);
    int sumPriorMonths(@Param("employeeId") String employeeId);
    String findOwner(@Param("careerId") long careerId);
    int insert(NewCareer career);
    int update(@Param("careerId") long careerId, @Param("employeeId") String employeeId,
               @Param("req") CareerRequest req);
    int delete(@Param("careerId") long careerId, @Param("employeeId") String employeeId);
}
