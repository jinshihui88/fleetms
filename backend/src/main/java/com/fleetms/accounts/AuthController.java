package com.fleetms.accounts;

import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/sign-in")
    public Map<String, Object> signIn(@RequestBody Map<String, Object> body) {
        return authService.signIn(str(body.get("email")), str(body.get("password")));
    }

    @PostMapping("/register")
    public Map<String, Object> register(@RequestBody Map<String, Object> body) {
        return authService.register(str(body.get("email")), str(body.get("password")), str(body.get("name")));
    }

    @PostMapping("/request-password-reset")
    public Map<String, Object> requestPasswordReset(@RequestBody Map<String, Object> body) {
        return authService.requestPasswordReset(str(body.get("email")));
    }

    @PostMapping("/reset-password")
    public Map<String, Object> resetPassword(@RequestBody Map<String, Object> body) {
        return authService.resetPassword(str(body.get("token")), str(body.get("password")));
    }

    @PostMapping("/organizations")
    public Map<String, Object> createOrganization(@RequestBody Map<String, Object> body) {
        return authService.createOrganization(str(body.get("name")));
    }

    @GetMapping("/me")
    public Map<String, Object> me() {
        return authService.currentUser();
    }

    private static String str(Object value) {
        return value == null ? null : String.valueOf(value);
    }
}
