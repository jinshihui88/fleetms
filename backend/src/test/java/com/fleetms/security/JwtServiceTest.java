package com.fleetms.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import org.junit.jupiter.api.Test;

class JwtServiceTest {
    @Test
    void generatesAndParsesBearerToken() {
        JwtService service = new JwtService(
                "test-secret-key-that-is-at-least-32-bytes-long", 3600);
        String token = service.generate("user-1", "kabwe-haulage");
        assertNotNull(token);
        assertEquals("user-1", service.parse(token).getSubject());
        assertEquals("kabwe-haulage", service.parse(token).get("org", String.class));
    }
}
