package com.yourjavaguy.millionrequests;

import org.junit.jupiter.api.Test;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureRestTestClient;
import org.springframework.test.web.servlet.client.RestTestClient;

@AutoConfigureRestTestClient
class MillionRequestsApplicationIntegrationTest extends BaseIntegrationTest {

    private final RestTestClient restTestClient;

    MillionRequestsApplicationIntegrationTest(RestTestClient restTestClient) {
        this.restTestClient = restTestClient;
    }

    @Test
    void should_report_ready_when_application_starts() {
        restTestClient.get().uri("/actuator/health/readiness")
                .exchange()
                .expectStatus().isOk();
    }
}
