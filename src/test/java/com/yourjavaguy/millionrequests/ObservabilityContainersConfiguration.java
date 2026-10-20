package com.yourjavaguy.millionrequests;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.testcontainers.grafana.LgtmStackContainer;
import org.testcontainers.utility.DockerImageName;

// dev-only (spring-boot:test-run); integration tests assert behaviour, not telemetry
@TestConfiguration(proxyBeanMethods = false)
class ObservabilityContainersConfiguration {

    @Bean
    @ServiceConnection
    LgtmStackContainer grafanaLgtmContainer() {
        return new LgtmStackContainer(DockerImageName.parse("grafana/otel-lgtm:0.37.0"));
    }
}
