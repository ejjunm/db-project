package com.prampt.career;

import com.prampt.career.dto.*;
import java.util.*;

/** 테스트용 메모리 Career */
public class FakeCareerMapper implements CareerMapper {
    public final Map<Long, String> owners = new LinkedHashMap<>();
    public final Map<Long, CareerItem> items = new LinkedHashMap<>();
    private long nextId = 1;

    public long add(String employeeId, String start, String end) {
        long id = nextId++;
        owners.put(id, employeeId);
        items.put(id, new CareerItem(id, "회사" + id, java.time.LocalDate.parse(start), java.time.LocalDate.parse(end), null, null));
        return id;
    }

    @Override public List<CareerItem> findByEmployee(String employeeId) {
        return items.values().stream().filter(c -> employeeId.equals(owners.get(c.careerId()))).toList();
    }
    @Override public int sumPriorMonths(String employeeId) { return 12 * findByEmployee(employeeId).size(); }
    @Override public String findOwner(long careerId) { return owners.get(careerId); }
    @Override public int insert(NewCareer c) {
        long id = nextId++;
        c.setCareerId(id);
        owners.put(id, c.getEmployeeId());
        items.put(id, new CareerItem(id, c.getCompanyName(), c.getStartDate(), c.getEndDate(),
            c.getRoleDescription(), c.getWorkDescription()));
        return 1;
    }
    @Override public int update(long careerId, String employeeId, CareerRequest req) {
        if (!employeeId.equals(owners.get(careerId))) return 0;
        items.put(careerId, new CareerItem(careerId, req.companyName(), req.startDate(), req.endDate(),
            req.roleDescription(), req.workDescription()));
        return 1;
    }
    @Override public int delete(long careerId, String employeeId) {
        if (!employeeId.equals(owners.get(careerId))) return 0;
        owners.remove(careerId);
        items.remove(careerId);
        return 1;
    }
}
