package com.prampt.history.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.history.dto.HistoryDto;
import com.prampt.history.mapper.HistoryMapper;
import java.time.LocalDate;
import java.time.Clock;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class HistoryService {
    private final HistoryMapper mapper;
    private final Clock clock;
    public HistoryService(HistoryMapper mapper, Clock clock) { this.mapper = mapper; this.clock = clock; }
    public List<HistoryDto> byEmployee(String employeeId) {
        if (mapper.countEmployee(employeeId) == 0) throw new BusinessException(ErrorCode.NOT_FOUND);
        return mapper.byEmployee(employeeId);
    }
    public List<HistoryDto> onDate(LocalDate date) {
        // SFR-005-01: 과거 또는 오늘의 투입 이력만 조회한다. 오늘은 서버 날짜 기준이다.
        if (date == null || date.isAfter(LocalDate.now(clock))) {
            throw new BusinessException(ErrorCode.INVALID_INPUT);
        }
        return mapper.onDate(date);
    }
}
