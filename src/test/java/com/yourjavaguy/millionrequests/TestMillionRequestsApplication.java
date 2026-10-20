package com.yourjavaguy.millionrequests;

import org.springframework.boot.SpringApplication;

public class TestMillionRequestsApplication {

    public static void main(String[] args) {
        SpringApplication.from(MillionRequestsApplication::main)
                .with(TestcontainersConfiguration.class, ObservabilityContainersConfiguration.class)
                .run(args);
    }
}
