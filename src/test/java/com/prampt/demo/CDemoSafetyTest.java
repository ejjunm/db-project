package com.prampt.demo;

import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.mock.web.MockHttpServletRequest;
import static org.assertj.core.api.Assertions.*;

class CDemoSafetyTest {
    private MockEnvironment isolatedEnvironment() {
        MockEnvironment env = new MockEnvironment();
        CDemoApplication.isolatedSettings().forEach((key, value) -> env.setProperty(key, value.toString()));
        return env;
    }

    @Test void testConfigurationRejectsExternalDatabaseAndNetworkBinding() {
        CDemoConfiguration.requireIsolatedDatabase(isolatedEnvironment());
        for (Map.Entry<String, String> override : Map.of(
                "spring.datasource.url", "jdbc:oracle:thin:@//example:1521/FREEPDB1",
                "spring.datasource.hikari.jdbc-url", "jdbc:h2:file:./persistent",
                "server.address", "0.0.0.0").entrySet()) {
            assertThatThrownBy(() -> CDemoConfiguration.requireIsolatedDatabase(
                    isolatedEnvironment().withProperty(override.getKey(), override.getValue())))
                .isInstanceOf(IllegalStateException.class);
        }
    }

    @Test void accountSwitchRotatesSessionAndLogoutClearsIt() {
        CDemoSessionController controller = new CDemoSessionController();
        MockHttpServletRequest request = new MockHttpServletRequest();
        assertThat(controller.current(request)).containsEntry("loggedIn", false);
        assertThat(controller.select(CDemoSessionController.DemoRole.MANAGER, request))
            .containsEntry("authLevel", "경영진");
        String firstId = request.getSession(false).getId();
        assertThat(controller.select(CDemoSessionController.DemoRole.EMPLOYEE, request))
            .containsEntry("employeeId", "20240002").containsEntry("authLevel", "일반직원");
        assertThat(request.getSession(false).getId()).isNotEqualTo(firstId);
        controller.logout(request);
        assertThat(controller.current(request)).containsEntry("loggedIn", false);
    }
}
