package com.prampt;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.prampt.evaluation.service.EvaluationService;
import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(properties = {
    "spring.datasource.url=jdbc:h2:mem:c-module;MODE=Oracle;DB_CLOSE_DELAY=-1",
    "spring.datasource.driver-class-name=org.h2.Driver",
    "spring.datasource.username=sa", "spring.datasource.password=",
    "spring.sql.init.mode=never"
})
@ActiveProfiles("oracle")
@AutoConfigureMockMvc
@Sql({"/c-module/schema.sql", "/c-module/data.sql"})
class CModuleIntegrationTest {
    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate jdbc;
    @Autowired ObjectMapper json;
    @Autowired EvaluationService evaluations;
    @Autowired java.time.Clock clock;

    /** 세션 권한은 요청마다 DB 값으로 맞춰지므로(SessionRefreshInterceptor) DB 권한도 같이 바꾼다 */
    private MockHttpSession session(String id, String role) {
        jdbc.update("UPDATE Employee SET AuthLevel = ? WHERE EmployeeID = ?", role, id);
        MockHttpSession s = new MockHttpSession();
        s.setAttribute(com.prampt.common.auth.LoginSession.KEY, new com.prampt.common.auth.SessionUser(id, "테스트", role)); return s;
    }
    private MockHttpSession manager() { return session("20240001", "경영진"); }
    private MockHttpSession employee() { return session("20240002", "일반직원"); }
    private MockHttpServletRequestBuilder[] managerRequests() {
        return new MockHttpServletRequestBuilder[] {
            get("/api/customers"), post("/api/customers").contentType(MediaType.APPLICATION_JSON).content("{}"),
            put("/api/customers/1").contentType(MediaType.APPLICATION_JSON).content("{}"),
            get("/api/customers/1/contacts"), post("/api/customers/1/contacts").contentType(MediaType.APPLICATION_JSON).content("{}"),
            put("/api/contacts/1").contentType(MediaType.APPLICATION_JSON).content("{}"),
            get("/api/history/employees/20240002"), get("/api/history/assignments?date=2026-01-01"),
            get("/api/evaluations?projectId=P2026001")
        };
    }

    @Test void allProtectedEndpointsRequireServerSessionBeforeValidation() throws Exception {
        for (var request : managerRequests()) {
            mvc.perform(request.header("employeeId", "20240001").header("authLevel", "경영진"))
                .andExpect(status().isUnauthorized()).andExpect(jsonPath("$.code").value("AUTH_REQUIRED"));
        }
        for (String path : new String[]{"/api/skills", "/api/history/me", "/api/evaluations/me"}) {
            mvc.perform(get(path)).andExpect(status().isUnauthorized());
        }
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Customer", Integer.class)).isEqualTo(2);
    }

    @Test void employeesCannotUseAnyManagerEndpoint() throws Exception {
        for (var request : managerRequests()) {
            mvc.perform(request.session(employee())).andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
        }
    }

    @Test void invalidSessionAttributesCannotGrantAccess() throws Exception {
        mvc.perform(get("/api/skills").session(session("E20240001", "경영진"))).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/skills").session(session("20240001", "admin"))).andExpect(status().isForbidden());
    }

    @Test void skillsUseDatabaseAndValidateCategory() throws Exception {
        mvc.perform(get("/api/skills").session(employee())).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(5)));
        mvc.perform(get("/api/skills?category=언어").session(employee()))
            .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].skillName").value("Java")).andExpect(jsonPath("$[0].skillId").isNumber());
        mvc.perform(get("/api/skills?category=잘못된값").session(employee())).andExpect(status().isBadRequest());
    }

    private MockHttpSession hr() { return session("20240004", "인사관리"); }

    private long requestSkill(MockHttpSession who, String name, String category, String expectedStatus) throws Exception {
        String body = mvc.perform(post("/api/me/skills/requests").session(who).contentType(MediaType.APPLICATION_JSON)
                .content("{\"skillName\":\"" + name + "\",\"category\":\"" + category + "\"}"))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.status").value(expectedStatus))
            .andReturn().getResponse().getContentAsString();
        return json.readTree(body).get("skillId").asLong();
    }

    @Test void requestedSkillIsPrivateUntilHrApproves() throws Exception {
        long id = requestSkill(employee(), "  Premiere   Pro ", "디자인·편집", "검토중");
        assertThat(jdbc.queryForObject("SELECT SkillName FROM Skill WHERE SkillID=?", String.class, id)).isEqualTo("Premiere Pro");
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM EmployeeSkill WHERE EmployeeID='20240002' AND SkillID=?",
            Integer.class, id)).isEqualTo(1);
        mvc.perform(get("/api/skills").session(employee())).andExpect(jsonPath("$", hasSize(5)));   // 공용 목록엔 아직 없음
        // 같은 이름(대소문자·공백 무시)을 다른 직원이 요청하면 같은 요청에 합류
        assertThat(requestSkill(manager(), "premierepro", "디자인·편집", "검토중")).isEqualTo(id);
        // 이미 승인된 기술이면 새로 만들지 않고 연결
        mvc.perform(post("/api/me/skills/requests").session(employee()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"skillName\":\"JAVA\",\"category\":\"언어\"}"))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.existing").value(true)).andExpect(jsonPath("$.skillName").value("Java"));

        mvc.perform(get("/api/skills/requests").session(employee())).andExpect(status().isForbidden());
        mvc.perform(get("/api/skills/requests").session(hr())).andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].holderCount").value(2))
            .andExpect(jsonPath("$[0].requestedByName").value("개발자"));
        mvc.perform(patch("/api/skills/" + id).session(hr()).contentType(MediaType.APPLICATION_JSON).content("{\"approve\":true}"))
            .andExpect(status().isNoContent());
        mvc.perform(get("/api/skills").session(employee())).andExpect(jsonPath("$", hasSize(6)));
    }

    @Test void mergeMovesHoldersAndRemovesDuplicate() throws Exception {
        long spring = jdbc.queryForObject("SELECT SkillID FROM Skill WHERE SkillName='Spring'", Long.class);
        jdbc.update("INSERT INTO EmployeeSkill VALUES ('20240001', ?)", spring);
        long alias = requestSkill(employee(), "스프링", "프레임워크", "검토중");
        requestSkill(manager(), "스프링", "프레임워크", "검토중");   // 20240001은 Spring도 이미 가짐
        mvc.perform(post("/api/skills/" + alias + "/merge").session(hr()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"targetSkillId\":" + spring + "}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.movedCount").value(1));
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Skill WHERE SkillID=?", Integer.class, alias)).isZero();
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM EmployeeSkill WHERE SkillID=?", Integer.class, spring)).isEqualTo(2);
        // 보유자가 있는 승인 기술은 삭제하지 않음
        mvc.perform(delete("/api/skills/" + spring).session(hr())).andExpect(status().isConflict());
        // 승인된 기술끼리는 병합하지 않음 (공용 목록 보호)
        long java = jdbc.queryForObject("SELECT SkillID FROM Skill WHERE SkillName='Java'", Long.class);
        mvc.perform(post("/api/skills/" + java + "/merge").session(hr()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"targetSkillId\":" + spring + "}"))
            .andExpect(status().isConflict());
    }

    @Test void pendingRequestsPerEmployeeAreLimited() throws Exception {
        for (String name : new String[]{"A도구", "B도구", "C도구"}) requestSkill(employee(), name, "도구", "검토중");
        mvc.perform(post("/api/me/skills/requests").session(employee()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"skillName\":\"D도구\",\"category\":\"도구\"}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("SFR-002-03"));
        long rejected = jdbc.queryForObject("SELECT SkillID FROM Skill WHERE SkillName='A도구'", Long.class);
        mvc.perform(delete("/api/skills/" + rejected).session(hr())).andExpect(status().isNoContent());
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM EmployeeSkill WHERE SkillID=?", Integer.class, rejected)).isZero();
    }

    @Test void hrSeesEvaluationAndIncentiveButNotProjectOperations() throws Exception {
        mvc.perform(get("/api/evaluations?projectId=P2026001").session(hr())).andExpect(status().isOk());
        mvc.perform(get("/api/history/incentive").session(hr())).andExpect(status().isOk());
        mvc.perform(get("/api/history/employees/20240002").session(hr())).andExpect(status().isOk());
        mvc.perform(get("/api/customers").session(hr())).andExpect(status().isForbidden());
        mvc.perform(get("/api/history/assignments?date=2026-01-01").session(hr())).andExpect(status().isForbidden());
        mvc.perform(delete("/api/evaluations/1").session(hr())).andExpect(status().isForbidden());
    }

    @Test void customerCreateReadUpdateUsesGeneratedIdAndChecksDuplicate() throws Exception {
        String body = mvc.perform(post("/api/customers").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\" 새고객 \"}"))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.customerId").isNumber())
            .andReturn().getResponse().getContentAsString();
        long id = json.readTree(body).get("customerId").asLong();
        assertThat(id).isGreaterThan(2);
        assertThat(jdbc.queryForObject("SELECT CustomerName FROM Customer WHERE CustomerID=?", String.class, id)).isEqualTo("새고객");
        mvc.perform(get("/api/customers").session(manager())).andExpect(jsonPath("$", hasSize(3)));
        mvc.perform(put("/api/customers/" + id).session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\"수정고객\"}"))
            .andExpect(status().isNoContent()).andExpect(content().string(""));
        assertThat(jdbc.queryForObject("SELECT CustomerName FROM Customer WHERE CustomerID=?", String.class, id)).isEqualTo("수정고객");
        mvc.perform(post("/api/customers").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\"한빛금융\"}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DAR-022"));
        mvc.perform(put("/api/customers/" + id).session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\"한빛금융\"}"))
            .andExpect(status().isConflict());
        mvc.perform(put("/api/customers/" + id).session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\"수정고객\"}"))
            .andExpect(status().isNoContent());
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Customer", Integer.class)).isEqualTo(3);
    }

    @Test void invalidCustomerInputsAndUnknownTargetsAreRejected() throws Exception {
        for (String body : new String[]{"{}", "{\"customerName\":\"   \"}",
                "{\"customerName\":\"이름\",\"customerId\":77}", "{\"customerName\":\"" + "가".repeat(101) + "\"}"}) {
            mvc.perform(post("/api/customers").session(manager()).contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("INVALID_INPUT"));
        }
        for (String id : new String[]{"0", "-1", "10000000000", "abc"}) {
            mvc.perform(get("/api/customers/" + id + "/contacts").session(manager())).andExpect(status().isBadRequest());
        }
        mvc.perform(put("/api/customers/999").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"customerName\":\"없음\"}"))
            .andExpect(status().isNotFound());
        mvc.perform(get("/api/customers/999/contacts").session(manager())).andExpect(status().isNotFound());
        mvc.perform(get("/api/customers/2/contacts").session(manager())).andExpect(content().json("[]"));
    }

    @Test void contactCreateUpdateKeepsOwningCustomer() throws Exception {
        String body = mvc.perform(post("/api/customers/1/contacts").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"contactName\":\"새 담당자\"}"))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        long id = json.readTree(body).get("contactId").asLong();
        mvc.perform(put("/api/contacts/" + id).session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"contactName\":\"변경담당자\",\"contactInfo\":\"010-1234-5678\"}"))
            .andExpect(status().isNoContent());
        mvc.perform(get("/api/customers/1/contacts").session(manager()))
            .andExpect(jsonPath("$", hasSize(2))).andExpect(jsonPath("$[*].contactName", hasItem("변경담당자")));
        mvc.perform(put("/api/contacts/" + id).session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"contactName\":\"탈취\",\"customerId\":2}"))
            .andExpect(status().isBadRequest());
        assertThat(jdbc.queryForObject("SELECT CustomerID FROM CustomerContact WHERE ContactID=?", Long.class, id)).isEqualTo(1L);
    }

    @Test void contactValidationAndUnknownParentReturnCommonErrors() throws Exception {
        for (String body : new String[]{"{}", "{\"contactName\":\" \"}",
                "{\"contactName\":\"" + "가".repeat(51) + "\"}",
                "{\"contactName\":\"담당자\",\"contactInfo\":\"" + "가".repeat(101) + "\"}"}) {
            mvc.perform(post("/api/customers/1/contacts").session(manager()).contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest());
        }
        mvc.perform(post("/api/customers/999/contacts").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"contactName\":\"담당자\"}"))
            .andExpect(status().isNotFound());
        mvc.perform(put("/api/contacts/999").session(manager()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"contactName\":\"담당자\"}"))
            .andExpect(status().isNotFound());
    }

    @Test void myHistoryAlwaysUsesSessionAndKeepsEachAssignmentPeriod() throws Exception {
        mvc.perform(get("/api/history/me?employeeId=20240001").session(employee()))
            .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(3)))
            .andExpect(jsonPath("$[*].employeeId", everyItem(is("20240002"))))
            .andExpect(jsonPath("$[0].assignStartDate").value("2026-01-01"))
            .andExpect(jsonPath("$[1].role").value("프로그래머"));
    }

    @Test void managerCanReadRetiredEmployeeAndEmptyHistory() throws Exception {
        mvc.perform(get("/api/history/employees/20240003").session(manager()))
            .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)));
        mvc.perform(get("/api/history/employees/20240004").session(manager())).andExpect(content().json("[]"));
        mvc.perform(get("/api/history/employees/99999999").session(manager())).andExpect(status().isNotFound());
        mvc.perform(get("/api/history/employees/E20240001").session(manager())).andExpect(status().isBadRequest());
    }

    @Test void asOfDateIncludesBothBoundariesAndRejectsInvalidDate() throws Exception {
        for (String date : new String[]{"2026-01-01", "2026-06-30"}) {
            mvc.perform(get("/api/history/assignments?date=" + date).session(manager()))
                .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(3)));
        }
        mvc.perform(get("/api/history/assignments?date=2026-07-01").session(manager()))
            .andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].projectId").value("P2026002"));
        for (String suffix : new String[]{"", "?date=bad", "?date=2026-02-30"}) {
            mvc.perform(get("/api/history/assignments" + suffix).session(manager())).andExpect(status().isBadRequest());
        }
    }

    @Test void asOfDateAllowsTodayAndPastButRejectsFuture() throws Exception {
        LocalDate today = LocalDate.now(clock);
        for (LocalDate date : new LocalDate[]{today.minusDays(1), today}) {
            mvc.perform(get("/api/history/assignments").param("date", date.toString()).session(manager()))
                .andExpect(status().isOk());
        }
        for (LocalDate date : new LocalDate[]{today.plusDays(1), today.plusYears(1)}) {
            mvc.perform(get("/api/history/assignments").param("date", date.toString()).session(manager()))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("INVALID_INPUT"));
        }
    }

    @Test void writtenEvaluationsExcludeReceivedCustomerEvaluationForAnyRole() throws Exception {
        // 고객이 PM 본인을 평가하고 같은 PM이 대리 입력한 경우에도 SER-007을 적용한다.
        jdbc.update("""
            INSERT INTO Evaluation(ProjectID, EvaluationType, EvaluateeEmployeeID,
                EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
                WorkScore, CommScore, EvaluationDate)
            VALUES ('P2026001', '고객', '20240001', NULL, 1, '20240001', 2, 3, DATE '2026-07-05')
            """);
        for (String role : new String[]{"경영진", "일반직원"}) {
            mvc.perform(get("/api/evaluations/me").session(session("20240001", role)))
                .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[*].evaluateeEmployeeId", everyItem(is("20240002"))))
                .andExpect(jsonPath("$[*].evaluationType", containsInAnyOrder("고객", "PM")));
        }
    }

    @Test void writtenEvaluationsIncludeCustomerInputButNotOtherWriters() throws Exception {
        mvc.perform(get("/api/evaluations/me").session(manager()))
            .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(2)))
            .andExpect(jsonPath("$[*].evaluationType", containsInAnyOrder("고객", "PM")));
        mvc.perform(get("/api/evaluations/me?employeeId=20240001").session(employee()))
            .andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].evaluationType").value("동료"));
    }

    @Test void resultsExcludeViewerFromDetailsAndAveragesWithoutAssignmentDuplication() throws Exception {
        mvc.perform(get("/api/evaluations?projectId=P2026001").session(manager()))
            .andExpect(status().isOk()).andExpect(jsonPath("$.evaluations", hasSize(3)))
            .andExpect(jsonPath("$.evaluations[*].evaluateeEmployeeId", everyItem(is("20240002"))))
            .andExpect(jsonPath("$.averages", hasSize(3)))
            .andExpect(jsonPath("$.averages[*].evaluationCount", everyItem(is(1))));
        mvc.perform(get("/api/evaluations?projectId=P2026001&type=동료").session(manager()))
            .andExpect(jsonPath("$.averages[0].workScoreAverage").value(5.0))
            .andExpect(jsonPath("$.averages[0].commScoreAverage").value(3.0));
        mvc.perform(get("/api/evaluations?employeeId=20240001").session(manager()))
            .andExpect(content().json("{\"averages\":[],\"evaluations\":[]}"));
        mvc.perform(get("/api/evaluations?employeeId=20240002&projectId=P2026002").session(manager()))
            .andExpect(content().json("{\"averages\":[],\"evaluations\":[]}"));
    }

    @Test void evaluationFiltersAreValidatedAndMissingTargetsAre404() throws Exception {
        for (String query : new String[]{"", "?type=PM", "?projectId=bad", "?employeeId=abc", "?projectId=P2026001&type=기타"}) {
            mvc.perform(get("/api/evaluations" + query).session(manager())).andExpect(status().isBadRequest());
        }
        mvc.perform(get("/api/evaluations?projectId=P9999999").session(manager())).andExpect(status().isNotFound());
        mvc.perform(get("/api/evaluations?employeeId=99999999").session(manager())).andExpect(status().isNotFound());
    }

    @Test void evaluationExistenceHelperIsReadyForProjectOwner() {
        assertThat(evaluations.existsByProject("P2026001")).isTrue();
        assertThat(evaluations.existsByProject("P2026002")).isFalse();
    }

    @Test void swaggerIncludesAllSixteenBusinessOperations() throws Exception {
        var doc = json.readTree(mvc.perform(get("/v3/api-docs")).andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString());
        for (String path : new String[]{"/api/skills", "/api/customers", "/api/customers/{customerId}",
                "/api/customers/{customerId}/contacts", "/api/contacts/{contactId}",
                "/api/history/me", "/api/history/employees/{employeeId}", "/api/history/assignments",
                "/api/evaluations/me", "/api/evaluations", "/api/projects/{projectId}/members",
                "/api/projects/{projectId}/customer-contacts", "/api/projects/{projectId}/evaluations", "/api/history/incentive"}) {
            assertThat(doc.path("paths").has(path)).as(path).isTrue();
        }
        assertThat(doc.path("paths").path("/api/customers").has("post")).isTrue();
        assertThat(doc.path("paths").path("/api/customers/{customerId}/contacts").has("post")).isTrue();
    }
}
