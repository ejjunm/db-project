package com.prampt.demo;

import com.prampt.PramptApplication;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(classes = {PramptApplication.class, CDemoConfiguration.class}, properties = {
    "spring.datasource.url=jdbc:h2:mem:c-swagger-demo;MODE=Oracle;DB_CLOSE_DELAY=-1",
    "spring.datasource.hikari.jdbc-url=jdbc:h2:mem:c-swagger-demo;MODE=Oracle;DB_CLOSE_DELAY=-1",
    "spring.datasource.driver-class-name=org.h2.Driver", "spring.datasource.username=sa", "spring.datasource.password=",
    "server.address=127.0.0.1", "spring.sql.init.mode=always",
    "spring.sql.init.schema-locations=classpath:c-module/schema.sql",
    "spring.sql.init.data-locations=classpath:c-module/data.sql,classpath:c-module/evaluation-demo.sql"
})
@ActiveProfiles({"oracle", "c-demo"})
@AutoConfigureMockMvc
class CDemoSessionIntegrationTest {
    @Autowired MockMvc mvc;

    @Test void demoAccountSwitchCreatesSessionAcceptedByAAndCInterceptors() throws Exception {
        var result = mvc.perform(post("/demo/session/MANAGER")).andExpect(status().isOk())
                .andExpect(jsonPath("$.loggedIn").value(true)).andReturn();
        var session = (MockHttpSession) result.getRequest().getSession(false);
        mvc.perform(get("/api/customers").session(session)).andExpect(status().isOk());
        mvc.perform(get("/api/projects/P2026001/customer-contacts").session(session)).andExpect(status().isOk());
        mvc.perform(delete("/demo/session").session(session)).andExpect(status().isNoContent());
        mvc.perform(get("/api/customers")).andExpect(status().isUnauthorized());
    }
}
