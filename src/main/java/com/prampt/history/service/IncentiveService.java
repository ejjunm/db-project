package com.prampt.history.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.employee.dto.TotalCareer;
import com.prampt.history.dto.IncentiveDtos.*;
import com.prampt.history.mapper.IncentiveMapper;
import java.time.Clock;
import java.time.LocalDate;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class IncentiveService {
    private final IncentiveMapper mapper;
    private final Clock clock;
    public IncentiveService(IncentiveMapper mapper, Clock clock) { this.mapper = mapper; this.clock = clock; }

    public Report report(LocalDate from, LocalDate to, String viewerId) {
        if ((from == null) != (to == null) || (from != null && from.isAfter(to)))
            throw new BusinessException(ErrorCode.INVALID_INPUT);
        LocalDate today = LocalDate.now(clock);
        Map<String, Employee> employees = new LinkedHashMap<>();
        for (Row row : mapper.assignments(from, to, today)) {
            Employee employee = employees.computeIfAbsent(row.employeeId(), id -> new Employee(id,
                    row.employeeName(), row.employmentStatus(), row.totalCareerMonths(),
                    TotalCareer.text(row.totalCareerMonths()), new ArrayList<>(), new ArrayList<>()));
            employee.assignments().add(new Assignment(row.assignmentId(), row.projectId(), row.projectName(),
                    row.role(), row.assignStartDate(), row.assignEndDate()));
        }
        for (AverageRow row : mapper.averages(from, to, viewerId)) {
            Employee employee = employees.get(row.employeeId());
            if (employee != null) employee.evaluationAverages().add(new Average(row.projectId(),
                    row.evaluationType(), row.evaluationCount(), row.workScoreAverage(), row.commScoreAverage()));
        }
        return new Report(from, to, today, List.copyOf(employees.values()));
    }
}
