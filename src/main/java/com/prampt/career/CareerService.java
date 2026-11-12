package com.prampt.career;

import com.prampt.career.CareerPolicy.Period;
import com.prampt.career.dto.*;
import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.employee.EmployeeMapper;
import com.prampt.employee.dto.EmployeeLock;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** A-08 경력 목록, A-09 등록, A-10 수정, A-19 삭제 (본인 경력만) */
@Profile("oracle")
@Service
public class CareerService {
    private final CareerMapper careerMapper;
    private final EmployeeMapper employeeMapper;

    public CareerService(CareerMapper careerMapper, EmployeeMapper employeeMapper) {
        this.careerMapper = careerMapper;
        this.employeeMapper = employeeMapper;
    }

    /** A-08 */
    @Transactional(readOnly = true)
    public CareerListResponse list(String employeeId) {
        return CareerListResponse.of(careerMapper.findByEmployee(employeeId), careerMapper.sumPriorMonths(employeeId));
    }

    /** A-09. 직원 행을 잠가 같은 사람의 동시 등록이 겹침 검사를 함께 통과하지 못하게 함 */
    @Transactional
    public long create(String employeeId, CareerRequest req) {
        EmployeeLock me = lockEmployee(employeeId);
        CareerPolicy.validate(new Period(null, req.startDate(), req.endDate()), me.hireDate(), periods(employeeId));
        NewCareer career = new NewCareer(employeeId, req);
        careerMapper.insert(career);
        return career.getCareerId();
    }

    /** A-10. 남의 경력이면 403, 없으면 404. 겹침 비교에서 자기 행은 제외 */
    @Transactional
    public void update(String employeeId, long careerId, CareerRequest req) {
        EmployeeLock me = lockEmployee(employeeId);
        requireOwn(employeeId, careerId, "수정");
        CareerPolicy.validate(new Period(careerId, req.startDate(), req.endDate()), me.hireDate(), periods(employeeId));
        careerMapper.update(careerId, employeeId, req);
    }

    /** A-19. 잘못 등록한 경력 삭제. 남의 경력이면 403, 없으면 404. 경력은 이력 보존(DAR-018) 대상이 아님 */
    @Transactional
    public void delete(String employeeId, long careerId) {
        lockEmployee(employeeId);
        requireOwn(employeeId, careerId, "삭제");
        careerMapper.delete(careerId, employeeId);
    }

    /** 경력 기간 목록 (A-15 입사일자 변경 검사에서도 사용) */
    public List<Period> periods(String employeeId) {
        return careerMapper.findByEmployee(employeeId).stream()
            .map(c -> new Period(c.careerId(), c.startDate(), c.endDate()))
            .toList();
    }

    private void requireOwn(String employeeId, long careerId, String action) {
        String owner = careerMapper.findOwner(careerId);
        if (owner == null) {
            throw new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, "경력을 찾을 수 없습니다.");
        }
        if (!owner.equals(employeeId)) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED.name(), HttpStatus.FORBIDDEN, "본인 경력만 " + action + "할 수 있습니다.");
        }
    }

    private EmployeeLock lockEmployee(String employeeId) {
        EmployeeLock me = employeeMapper.lockForUpdate(employeeId);
        if (me == null) {
            throw new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, "직원을 찾을 수 없습니다.");
        }
        return me;
    }
}
