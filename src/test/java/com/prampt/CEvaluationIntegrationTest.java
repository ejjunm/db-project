package com.prampt;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.prampt.common.auth.LoginSession;
import com.prampt.common.auth.SessionUser;
import java.time.*;
import java.util.List;
import java.util.concurrent.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(properties = {
    "spring.datasource.url=jdbc:h2:mem:c-evaluation;MODE=Oracle;DB_CLOSE_DELAY=-1;LOCK_TIMEOUT=10000",
    "spring.datasource.driver-class-name=org.h2.Driver",
    "spring.datasource.username=sa", "spring.datasource.password=", "spring.sql.init.mode=never"
})
@ActiveProfiles("oracle")
@AutoConfigureMockMvc
@Sql({"/c-module/schema.sql", "/c-module/data.sql"})
@Import(CEvaluationIntegrationTest.FixedTime.class)
class CEvaluationIntegrationTest {
    @TestConfiguration static class FixedTime {
        @Bean @Primary Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-11-06T03:00:00Z"), ZoneId.of("Asia/Seoul"));
        }
    }
    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate jdbc;
    @Autowired ObjectMapper json;
    private static final String PROJECT = "P2026003";

    private MockHttpSession user(String id, String role) {
        var session = new MockHttpSession();
        session.setAttribute(LoginSession.KEY, new SessionUser(id, "테스트", role));
        return session;
    }
    private MockHttpSession pm() { return user("20240001", "경영진"); }
    private MockHttpSession peer() { return user("20240002", "일반직원"); }
    private String input(String type, String target, Long contact) {
        return "{\"evaluationType\":\"" + type + "\",\"evaluateeEmployeeId\":\"" + target
                + "\",\"workScore\":4,\"commScore\":5"
                + (contact == null ? "" : ",\"evaluatorContactId\":" + contact) + "}";
    }
    private ResultActions register(MockHttpSession session, String body) throws Exception {
        return mvc.perform(post("/api/projects/" + PROJECT + "/evaluations").session(session)
                .contentType(MediaType.APPLICATION_JSON).content(body));
    }
    @BeforeEach void sampleProject() {
        jdbc.update("INSERT INTO Project VALUES (?, '추가 완료 프로젝트', 1, DATE '2026-07-01', DATE '2026-09-30', NULL)", PROJECT);
        for (String id : List.of("20240001", "20240002", "20240003"))
            jdbc.update("INSERT INTO Participation VALUES (?, ?)", id, PROJECT);
        for (String[] pair : new String[][] {{"20240001", "PM"}, {"20240002", "프로그래머"},
                {"20240002", "테스터"}, {"20240003", "테스터"}})
            jdbc.update("INSERT INTO Assignment(EmployeeID,ProjectID,Role,AssignStartDate,AssignEndDate) VALUES (?,?,?,DATE '2026-07-01',DATE '2026-09-30')",
                    pair[0], PROJECT, pair[1]);
    }

    @Test void allNewEndpointsRequireRealServerSession() throws Exception {
        for (String path : List.of("/api/projects/" + PROJECT + "/members",
                "/api/projects/" + PROJECT + "/customer-contacts", "/api/history/incentive"))
            mvc.perform(get(path)).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/projects/" + PROJECT + "/evaluations").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/api/history/incentive").session(peer())).andExpect(status().isForbidden());
    }

    @Test void membersGroupRolesExcludeRetiredAndAllowPastParticipantsOrManagement() throws Exception {
        mvc.perform(get("/api/projects/" + PROJECT + "/members").session(peer()))
                .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[*].employeeId", not(hasItem("20240003"))))
                .andExpect(jsonPath("$[1].employeeId").value("20240002"))
                .andExpect(jsonPath("$[1].roles", containsInAnyOrder("프로그래머", "테스터")));
        mvc.perform(get("/api/projects/" + PROJECT + "/members").session(user("20240004", "일반직원")))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/projects/" + PROJECT + "/members").session(user("20240004", "경영진")))
                .andExpect(status().isOk());
        mvc.perform(get("/api/projects/P9999999/members").session(pm())).andExpect(status().isNotFound());
        mvc.perform(get("/api/projects/bad/members").session(pm())).andExpect(status().isBadRequest());
    }

    @Test void customerContactsAreRestrictedToProjectPmEvenForManagers() throws Exception {
        mvc.perform(get("/api/projects/" + PROJECT + "/customer-contacts").session(pm()))
                .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].contactId").value(1)).andExpect(jsonPath("$[0].contactInfo").doesNotExist());
        for (var session : List.of(peer(), user("20240004", "경영진")))
            mvc.perform(get("/api/projects/" + PROJECT + "/customer-contacts").session(session)).andExpect(status().isForbidden());
    }

    @Test void allThreeTypesUseServerIdentitiesAndDate() throws Exception {
        register(pm(), input("PM", "20240002", null)).andExpect(status().isCreated()).andExpect(jsonPath("$.evaluationId").isNumber());
        register(pm(), input("고객", "20240002", 1L)).andExpect(status().isCreated());
        register(peer(), input("동료", "20240001", null)).andExpect(status().isCreated());
        assertThat(jdbc.queryForList("SELECT EvaluationDate FROM Evaluation WHERE ProjectID=?", LocalDate.class, PROJECT))
                .containsOnly(LocalDate.of(2026, 11, 6));
        var customer = jdbc.queryForMap("SELECT EvaluatorEmployeeID,EvaluatorContactID,InputByEmployeeID FROM Evaluation WHERE ProjectID=? AND EvaluationType='고객'", PROJECT);
        assertThat(customer).containsEntry("EVALUATOREMPLOYEEID", null).containsEntry("EVALUATORCONTACTID", 1L)
                .containsEntry("INPUTBYEMPLOYEEID", "20240001");
        var pmRow = jdbc.queryForMap("SELECT EvaluatorEmployeeID,EvaluatorContactID,InputByEmployeeID FROM Evaluation WHERE ProjectID=? AND EvaluationType='PM'", PROJECT);
        assertThat(pmRow).containsEntry("EVALUATOREMPLOYEEID", "20240001").containsEntry("INPUTBYEMPLOYEEID", null)
                .containsEntry("EVALUATORCONTACTID", null);
    }

    @Test void customerCanEvaluatePmButPmCannotReadReceivedResults() throws Exception {
        register(pm(), input("고객", "20240001", 1L)).andExpect(status().isCreated());
        mvc.perform(get("/api/evaluations?projectId=" + PROJECT).session(pm()))
                .andExpect(content().json("{\"averages\":[],\"evaluations\":[]}"));
        mvc.perform(get("/api/evaluations/me").session(pm()))
                .andExpect(jsonPath("$[*].evaluateeEmployeeId", everyItem(not("20240001"))));
        mvc.perform(get("/api/history/incentive").session(pm())).andExpect(status().isOk())
                .andExpect(jsonPath("$.employees[0].evaluationAverages", empty()));
    }

    @Test void pmAndPeerRolesCannotBeSubstituted() throws Exception {
        register(peer(), input("PM", "20240001", null)).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("DAR-011"));
        register(pm(), input("동료", "20240002", null)).andExpect(status().isForbidden());
        register(peer(), input("고객", "20240001", 1L)).andExpect(status().isForbidden());
        register(user("20240004", "경영진"), input("고객", "20240002", 1L)).andExpect(status().isForbidden());
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Evaluation WHERE ProjectID=?", Integer.class, PROJECT)).isZero();
    }

    @Test void selfNonParticipantAndRetiredTargetsAreRejected() throws Exception {
        register(pm(), input("PM", "20240001", null)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("DAR-010"));
        register(peer(), input("동료", "20240002", null)).andExpect(status().isBadRequest());
        register(pm(), input("PM", "20240004", null)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("DAR-009"));
        register(pm(), input("PM", "20240003", null)).andExpect(status().isConflict());
        register(user("20240003", "일반직원"), input("동료", "20240002", null)).andExpect(status().isConflict());
    }

    @Test void customerSourceMustBelongToProjectAndEmployeeSourceMustBeAbsent() throws Exception {
        jdbc.update("INSERT INTO CustomerContact(CustomerID,ContactName) VALUES (2,'다른 발주처')");
        register(pm(), input("고객", "20240002", null)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("DAR-012"));
        register(pm(), input("고객", "20240002", 2L)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("DAR-009"));
        register(pm(), input("PM", "20240002", 1L)).andExpect(status().isBadRequest());
    }

    @Test void scoresMustBeRequiredIntegersAndCommentsAreBounded() throws Exception {
        String valid = input("PM", "20240002", null);
        for (String value : List.of("0", "6", "1.5", "null"))
            register(pm(), valid.replace("\"workScore\":4", "\"workScore\":" + value)).andExpect(status().isBadRequest());
        register(pm(), valid.replace("\"commScore\":5", "\"commScore\":2.9")).andExpect(status().isBadRequest());
        register(pm(), valid.replace(",\"workScore\":4", "")).andExpect(status().isBadRequest());
        register(pm(), valid.replace("\"PM\"", "\"PM평가\"")).andExpect(status().isBadRequest());
        register(pm(), valid.replace("}", ",\"workComment\":\"" + "가".repeat(1001) + "\"}")).andExpect(status().isBadRequest());
        register(pm(), valid.replace("}", ",\"workComment\":\"" + "가".repeat(1000) + "\"}")).andExpect(status().isCreated());
    }

    @Test void identitiesAndRegistrationDateCannotBeSpoofed() throws Exception {
        for (String extra : List.of("\"evaluatorEmployeeId\":\"20240004\"", "\"inputByEmployeeId\":\"20240004\"",
                "\"evaluationDate\":\"2020-01-01\"", "\"evaluationId\":123"))
            register(pm(), input("PM", "20240002", null).replace("}", "," + extra + "}")).andExpect(status().isBadRequest());
    }

    @Test void evaluationStartsAfterActualEndIncludingSuspensionDate() throws Exception {
        jdbc.update("UPDATE Project SET EndDate=DATE '2026-11-06' WHERE ProjectID=?", PROJECT);
        register(pm(), input("PM", "20240002", null)).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DAR-014"));
        jdbc.update("UPDATE Project SET EndDate=DATE '2026-12-31', SuspendDate=DATE '2026-11-05' WHERE ProjectID=?", PROJECT);
        register(pm(), input("PM", "20240002", null)).andExpect(status().isCreated());
    }

    @Test void duplicateSourceReturns409WithoutExtraRows() throws Exception {
        for (String type : List.of("PM", "고객", "동료")) {
            var session = type.equals("동료") ? peer() : pm();
            String body = input(type, type.equals("동료") ? "20240001" : "20240002", type.equals("고객") ? 1L : null);
            register(session, body).andExpect(status().isCreated());
            register(session, body).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DAR-013"));
        }
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Evaluation WHERE ProjectID=?", Integer.class, PROJECT)).isEqualTo(3);
    }

    @Test void simultaneousDuplicateRequestsProduceOneEvaluation() throws Exception {
        var start = new CountDownLatch(1);
        try (var workers = Executors.newFixedThreadPool(2)) {
            Callable<Integer> call = () -> {
                start.await();
                return register(pm(), input("고객", "20240002", 1L)).andReturn().getResponse().getStatus();
            };
            Future<Integer> first = workers.submit(call), second = workers.submit(call);
            start.countDown();
            assertThat(List.of(first.get(15, TimeUnit.SECONDS), second.get(15, TimeUnit.SECONDS))).containsExactlyInAnyOrder(201, 409);
        }
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM Evaluation WHERE ProjectID=?", Integer.class, PROJECT)).isEqualTo(1);
    }

    @Test void bProjectDateChangeIsBlockedAfterCEvaluationRegistration() throws Exception {
        register(pm(), input("PM", "20240002", null)).andExpect(status().isCreated());
        mvc.perform(put("/api/projects/" + PROJECT).session(pm()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"projectName\":\"변경\",\"customerId\":1,\"startDate\":\"2026-07-01\",\"endDate\":\"2026-10-31\"}"))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DAR-014"));
        assertThat(jdbc.queryForObject("SELECT EndDate FROM Project WHERE ProjectID=?", LocalDate.class, PROJECT)).isEqualTo(LocalDate.of(2026, 9, 30));
    }

    @Test void bCustomerChangeCannotInvalidateExistingCustomerEvaluation() throws Exception {
        register(pm(), input("고객", "20240002", 1L)).andExpect(status().isCreated());
        String update = "{\"projectName\":\"이름 변경\",\"customerId\":1,\"startDate\":\"2026-07-01\",\"endDate\":\"2026-09-30\"}";
        mvc.perform(put("/api/projects/" + PROJECT).session(pm()).contentType(MediaType.APPLICATION_JSON)
                .content(update.replace("\"customerId\":1", "\"customerId\":2")))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DAR-009"));
        mvc.perform(put("/api/projects/" + PROJECT).session(pm()).contentType(MediaType.APPLICATION_JSON).content(update))
                .andExpect(status().isNoContent());
        assertThat(jdbc.queryForObject("SELECT CustomerID FROM Project WHERE ProjectID=?", Long.class, PROJECT)).isEqualTo(1L);
    }

    @Test void bCustomerChangeIsStillAllowedWithoutCustomerEvaluations() throws Exception {
        register(pm(), input("PM", "20240002", null)).andExpect(status().isCreated());
        mvc.perform(put("/api/projects/" + PROJECT).session(pm()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"projectName\":\"이름 변경\",\"customerId\":2,\"startDate\":\"2026-07-01\",\"endDate\":\"2026-09-30\"}"))
                .andExpect(status().isNoContent());
    }

    @Test void incentiveKeepsAssignmentsButDoesNotMultiplyEvaluationCountsOrCareer() throws Exception {
        jdbc.update("INSERT INTO Career(EmployeeID,CompanyName,StartDate,EndDate) VALUES ('20240002','전직장1',DATE '2022-01-01',DATE '2022-06-30'),('20240002','전직장2',DATE '2022-07-01',DATE '2022-12-31')");
        mvc.perform(get("/api/history/incentive?from=2026-01-01&to=2026-06-30").session(pm()))
                .andExpect(status().isOk()).andExpect(jsonPath("$.careerAsOfDate").value("2026-11-06"))
                .andExpect(jsonPath("$.employees", hasSize(3)))
                .andExpect(jsonPath("$.employees[0].evaluationAverages", empty()))
                .andExpect(jsonPath("$.employees[1].assignments", hasSize(2)))
                .andExpect(jsonPath("$.employees[1].totalCareerMonths").value(46))
                .andExpect(jsonPath("$.employees[1].evaluationAverages", hasSize(3)))
                .andExpect(jsonPath("$.employees[1].evaluationAverages[*].evaluationCount", everyItem(is(1))))
                .andExpect(jsonPath("$.employees[2].totalCareerMonths").doesNotExist());
        mvc.perform(get("/api/history/incentive").session(pm())).andExpect(status().isOk())
                .andExpect(jsonPath("$.employees[1].assignments", hasSize(5)));
    }

    @Test void incentiveValidatesPeriodAndIncludesBoundariesAndEmptyResults() throws Exception {
        for (String query : List.of("?from=2026-01-01", "?to=2026-12-31", "?from=2026-12-31&to=2026-01-01", "?from=bad&to=2026-01-01"))
            mvc.perform(get("/api/history/incentive" + query).session(pm())).andExpect(status().isBadRequest());
        mvc.perform(get("/api/history/incentive?from=2026-06-30&to=2026-06-30").session(pm()))
                .andExpect(status().isOk()).andExpect(jsonPath("$.employees[1].assignments", hasSize(1)));
        mvc.perform(get("/api/history/incentive?from=2020-01-01&to=2020-12-31").session(pm()))
                .andExpect(status().isOk()).andExpect(jsonPath("$.employees", empty()));
    }

    @Test void latestSkillCategoryIsAvailableAndDbRequiresCategory() throws Exception {
        mvc.perform(get("/api/skills?category=기타").session(peer())).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].skillName").value("업무분석"));
        assertThatThrownBy(() -> jdbc.update("INSERT INTO Skill(SkillName) VALUES ('누락')"))
                .isInstanceOf(org.springframework.dao.DataIntegrityViolationException.class);
    }
}
