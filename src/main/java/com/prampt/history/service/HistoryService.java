package com.prampt.history.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.history.dto.HistoryDto;
import com.prampt.history.mapper.HistoryMapper;
import java.time.LocalDate;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class HistoryService {
    private final HistoryMapper mapper;
    public HistoryService(HistoryMapper mapper) { this.mapper = mapper; }
    public List<HistoryDto> byEmployee(String employeeId) {
        if (mapper.countEmployee(employeeId) == 0) throw new BusinessException(ErrorCode.NOT_FOUND);
        return mapper.byEmployee(employeeId);
    }
    public List<HistoryDto> onDate(LocalDate date) { return mapper.onDate(date); }
}
