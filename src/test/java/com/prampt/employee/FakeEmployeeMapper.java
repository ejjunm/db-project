package com.prampt.employee;

import com.prampt.common.auth.SessionUser;
import com.prampt.employee.dto.*;
import com.prampt.employee.dto.AssignableEmployee;
import java.time.LocalDate;
import java.util.*;
import org.springframework.dao.DuplicateKeyException;

/** 테스트용 메모리 Employee/EmployeeSkill. 제약조건(UNIQUE, PK, FK)을 흉내 냅니다. 총 경력은 SQL 계산이라 고정값. */
public class FakeEmployeeMapper implements EmployeeMapper {
    public static class Emp {
        public String employeeId, loginId, password, name, rrnEncrypted, rrnHash, education, jobGroup,
            authLevel = "일반직원", techGrade, status = "재직", inviteCodeHash;
        public LocalDate hireDate, inviteExpiresAt;
        public final Set<Long> skills = new TreeSet<>();
        public int updates;   // UpdatedAt 갱신 횟수 (A-공통6 확인용)
    }

    public final Map<String, Emp> employees = new LinkedHashMap<>();
    /** 기술 목록. 3번은 20260002가 요청해 검토중인 기술 */
    public final Map<Long, SkillItem> skillCatalog = new HashMap<>(Map.of(
        1L, new SkillItem(1L, "Java", "언어", "승인"), 2L, new SkillItem(2L, "Oracle", "DBMS", "승인"),
        3L, new SkillItem(3L, "CapCut", "디자인·편집", "검토중")));
    public final Map<Long, String> skillRequestedBy = new HashMap<>(Map.of(3L, "20260002"));
    public String lastLoginLookup;
    public EmployeeSearchCondition lastSearch;
    public Integer totalCareerMonths = 27;

    public Emp add(String id, String loginId, String passwordHash, String jobGroup, String authLevel, String status,
                   LocalDate hireDate) {
        Emp e = new Emp();
        e.employeeId = id; e.loginId = loginId; e.password = passwordHash; e.name = "직원" + id;
        e.jobGroup = jobGroup; e.authLevel = authLevel; e.status = status; e.hireDate = hireDate;
        e.education = "학사"; e.rrnHash = "hash" + id;
        employees.put(id, e);
        return e;
    }

    private Optional<Emp> byLogin(String loginId) {
        return employees.values().stream().filter(e -> Objects.equals(e.loginId, loginId)).findFirst();
    }

    @Override public int insertRegistered(String employeeId, String employeeName, String rrnEncrypted, String rrnHash,
                                          String finalEducation, LocalDate hireDate, String jobGroup, String techGrade,
                                          String inviteCodeHash, LocalDate inviteExpiresAt) {
        if (employees.containsKey(employeeId)) throw new DuplicateKeyException("PK_EMPLOYEE");
        if (employees.values().stream().anyMatch(e -> rrnHash.equals(e.rrnHash))) {
            throw new DuplicateKeyException("insert failed", new java.sql.SQLException(
                "ORA-00001: unique constraint (PRAMPT.UQ_EMPLOYEE_RRNHASH) violated"));
        }
        Emp e = add(employeeId, null, null, jobGroup, "일반직원", "재직", hireDate);
        e.name = employeeName; e.rrnEncrypted = rrnEncrypted; e.rrnHash = rrnHash; e.education = finalEducation;
        e.techGrade = techGrade; e.inviteCodeHash = inviteCodeHash; e.inviteExpiresAt = inviteExpiresAt;
        return 1;
    }

    @Override public int updateInvite(String employeeId, String inviteCodeHash, LocalDate inviteExpiresAt) {
        Emp e = employees.get(employeeId);
        if (e == null || e.loginId != null) return 0;
        return update(employeeId, x -> { x.inviteCodeHash = inviteCodeHash; x.inviteExpiresAt = inviteExpiresAt; });
    }

    @Override public int deleteUnregistered(String employeeId) {
        Emp e = employees.get(employeeId);
        if (e == null || e.loginId != null) return 0;
        employees.remove(employeeId);
        return 1;
    }

    @Override public boolean existsLoginId(String loginId) { return byLogin(loginId).isPresent(); }

    @Override public SignupTarget findSignupTarget(String employeeId) {
        Emp e = employees.get(employeeId);
        return e == null ? null
            : new SignupTarget(e.employeeId, e.name, e.inviteCodeHash, e.inviteExpiresAt, e.hireDate, e.jobGroup, e.status,
                e.loginId != null);
    }

    @Override public int activateAccount(String employeeId, String loginId, String password) {
        Emp e = employees.get(employeeId);
        if (e == null || e.loginId != null || !"재직".equals(e.status)) return 0;
        if (existsLoginId(loginId)) throw new DuplicateKeyException("UQ_EMPLOYEE_LOGINID");
        return update(employeeId, x -> { x.loginId = loginId; x.password = password; x.inviteCodeHash = null; x.inviteExpiresAt = null; });
    }

    @Override public LoginAccount findLoginAccount(String loginId) {
        lastLoginLookup = loginId;
        return byLogin(loginId).map(e -> new LoginAccount(e.employeeId, e.name, e.password, e.authLevel, e.status))
            .orElse(null);
    }

    @Override public AssignableEmployee findAssignable(String id) {
        Emp e = employees.get(id);
        return e == null ? null : new AssignableEmployee(id, e.hireDate, "개발".equals(e.jobGroup) && "재직".equals(e.status));
    }

    @Override public SessionUser findActiveSessionUser(String id) {
        Emp e = employees.get(id);
        return e == null || !"재직".equals(e.status) ? null : new SessionUser(e.employeeId, e.name, e.authLevel);
    }
    @Override public String findEmploymentStatus(String id) {
        Emp e = employees.get(id);
        return e == null ? null : e.status;
    }

    private EmployeeRow row(Emp e) {
        return new EmployeeRow(e.employeeId, e.loginId, e.name, e.rrnEncrypted, e.education, e.hireDate, e.jobGroup,
            e.authLevel, e.techGrade, e.status, "퇴직".equals(e.status) ? null : totalCareerMonths, e.inviteExpiresAt);
    }

    @Override public EmployeeRow findRow(String id, LocalDate today) {
        Emp e = employees.get(id);
        return e == null ? null : row(e);
    }

    @Override public List<EmployeeRow> search(EmployeeSearchCondition cond, LocalDate today) {
        lastSearch = cond;
        return employees.values().stream()
            .filter(e -> cond.jobGroup() == null || cond.jobGroup().equals(e.jobGroup))
            .filter(e -> cond.status() == null || cond.status().equals(e.status))
            .filter(e -> cond.authLevel() == null || cond.authLevel().equals(e.authLevel))
            .filter(e -> cond.hasAccount() == null || cond.hasAccount() == (e.loginId != null))
            .filter(e -> cond.skillId() == null || e.skills.contains(cond.skillId()))
            .map(this::row).toList();
    }

    @Override public List<SkillItem> findSkills(String id) {
        return employees.get(id).skills.stream().map(skillCatalog::get).toList();
    }

    @Override public EmployeeLock lockForUpdate(String id) {
        Emp e = employees.get(id);
        return e == null ? null : new EmployeeLock(id, e.hireDate, e.jobGroup, e.status, e.password, e.authLevel);
    }

    private int update(String id, java.util.function.Consumer<Emp> change) {
        Emp e = employees.get(id);
        if (e == null) return 0;
        change.accept(e);
        e.updates++;
        return 1;
    }

    @Override public int updateMe(String id, String name, String edu) {
        return update(id, e -> { e.name = name; e.education = edu; });
    }
    @Override public int updatePassword(String id, String hash) { return update(id, e -> e.password = hash); }
    @Override public int updateHr(String id, String techGrade, String enc, String hash, LocalDate hireDate, String jobGroup) {
        if (hash != null && employees.values().stream().anyMatch(o -> !o.employeeId.equals(id) && hash.equals(o.rrnHash))) {
            throw new DuplicateKeyException("UQ_EMPLOYEE_RRNHASH");
        }
        return update(id, e -> {
            if (techGrade != null) e.techGrade = techGrade;
            if (enc != null) { e.rrnEncrypted = enc; e.rrnHash = hash; }
            if (hireDate != null) e.hireDate = hireDate;
            if (jobGroup != null) e.jobGroup = jobGroup;
        });
    }
    @Override public int updateAuthLevel(String id, String level) { return update(id, e -> e.authLevel = level); }
    @Override public int updateStatus(String id, String status) { return update(id, e -> e.status = status); }

    /** 승인된 기술 또는 본인이 요청한 검토중 기술만 (insertSkill의 INSERT … SELECT 조건) */
    @Override public int insertSkill(String id, long skillId) {
        SkillItem skill = skillCatalog.get(skillId);
        if (skill == null || !("승인".equals(skill.status()) || id.equals(skillRequestedBy.get(skillId)))) return 0;
        if (!employees.get(id).skills.add(skillId)) throw new DuplicateKeyException("PK_EMPLOYEESKILL");
        return 1;
    }
    @Override public int deleteSkill(String id, long skillId) { return employees.get(id).skills.remove(skillId) ? 1 : 0; }
    @Override public int deleteWithdrawnRequest(String id, long skillId) {
        SkillItem skill = skillCatalog.get(skillId);
        boolean unused = employees.values().stream().noneMatch(e -> e.skills.contains(skillId));
        if (skill == null || !"검토중".equals(skill.status()) || !id.equals(skillRequestedBy.get(skillId)) || !unused) return 0;
        skillCatalog.remove(skillId); skillRequestedBy.remove(skillId);
        return 1;
    }
}
