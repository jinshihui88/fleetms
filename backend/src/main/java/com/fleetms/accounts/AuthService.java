package com.fleetms.accounts;

import com.fleetms.accounts.entity.Organization;
import com.fleetms.accounts.entity.Permission;
import com.fleetms.accounts.entity.Token;
import com.fleetms.accounts.entity.User;
import com.fleetms.accounts.entity.UserOrganization;
import com.fleetms.accounts.mapper.OrganizationMapper;
import com.fleetms.accounts.mapper.PermissionMapper;
import com.fleetms.accounts.mapper.RolePermissionMapper;
import com.fleetms.accounts.mapper.TokenMapper;
import com.fleetms.accounts.mapper.UserMapper;
import com.fleetms.accounts.mapper.UserOrganizationMapper;
import com.fleetms.accounts.mapper.UserRoleMapper;
import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import com.fleetms.security.JwtService;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {
    private final UserMapper users;
    private final OrganizationMapper organizations;
    private final UserOrganizationMapper memberships;
    private final UserRoleMapper userRoles;
    private final RolePermissionMapper rolePermissions;
    private final PermissionMapper permissions;
    private final TokenMapper tokens;
    private final JwtService jwtService;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(12);

    public AuthService(UserMapper users, OrganizationMapper organizations,
                       UserOrganizationMapper memberships, UserRoleMapper userRoles,
                       RolePermissionMapper rolePermissions, PermissionMapper permissions,
                       TokenMapper tokens, JwtService jwtService) {
        this.users = users;
        this.organizations = organizations;
        this.memberships = memberships;
        this.userRoles = userRoles;
        this.rolePermissions = rolePermissions;
        this.permissions = permissions;
        this.tokens = tokens;
        this.jwtService = jwtService;
    }

    public Map<String, Object> signIn(String email, String password) {
        User user = users.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Invalid email or password."));
        if (user.getHashedPassword() == null || !encoder.matches(password, user.getHashedPassword())) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Invalid email or password.");
        }
        List<Map<String, Object>> orgs = organizationsFor(user);
        String firstOrg = orgs.isEmpty() ? null : String.valueOf(orgs.get(0).get("public_id"));
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("token", jwtService.generate(user.getId(), firstOrg));
        result.put("token_type", "Bearer");
        result.put("user_id", user.getId());
        result.put("organizations", orgs);
        return result;
    }

    @Transactional
    public Map<String, Object> register(String email, String password, String name) {
        if (email == null || email.isBlank() || password == null || password.length() < 8) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "A valid email and password (8+ chars) are required.");
        }
        if (users.existsByEmail(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "An account with this email already exists.");
        }
        User user = new User();
        user.setId(UUID.randomUUID().toString());
        user.setEmail(email.toLowerCase());
        user.setHashedPassword(encoder.encode(password));
        user.setUsername(name);
        user.setConfirmedAt(LocalDateTime.now());
        user.setSuperAdmin(false);
        users.insert(user);
        return Map.of("message", "Registration successful. Please log in.");
    }

    @Transactional
    public Map<String, Object> requestPasswordReset(String email) {
        User user = users.findByEmail(email).orElse(null);
        if (user != null) {
            Token token = new Token();
            token.setId(UUID.randomUUID().toString());
            token.setJti(UUID.randomUUID().toString());
            token.setSubject(user.getId());
            token.setPurpose("password_reset");
            token.setExpiresAt(LocalDateTime.now().plusHours(2));
            token.setCreatedAt(LocalDateTime.now());
            tokens.insert(token);
        }
        // Always return the same message to avoid account enumeration.
        return Map.of("message", "Password reset instructions sent.");
    }

    @Transactional
    public Map<String, Object> resetPassword(String resetToken, String password) {
        if (resetToken == null || password == null || password.length() < 8) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid token or password.");
        }
        Token token = tokens.findByJtiAndPurpose(resetToken, "password_reset")
                .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "Invalid or expired token."));
        if (token.getExpiresAt() == null || token.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid or expired token.");
        }
        User user = users.selectById(token.getSubject());
        if (user == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid or expired token.");
        }
        user.setHashedPassword(encoder.encode(password));
        users.updateById(user);
        tokens.deleteById(token.getId());
        return Map.of("message", "Password reset successful. Please log in.");
    }

    public List<Map<String, Object>> organizationsFor(User user) {
        List<Map<String, Object>> result = new ArrayList<>();
        Map<String, String> names = new HashMap<>();
        for (Permission permission : permissions.selectList(null)) {
            names.put(permission.getId(), permission.getName());
        }
        for (UserOrganization m : memberships.findByUserIdAndStatus(user.getId(), "active")) {
            Organization org = organizations.selectById(m.getOrganizationId());
            if (org == null || !"active".equalsIgnoreCase(org.getStatus())) continue;
            Set<String> perms = new HashSet<>();
            List<String> roleIds = userRoles.findRoleIds(user.getId(), org.getId());
            if (!roleIds.isEmpty()) {
                rolePermissions.findByRoleIds(roleIds).forEach(rp -> {
                    String name = names.get(rp.getPermissionId());
                    if (name != null) perms.add(name);
                });
            }
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", org.getId());
            item.put("public_id", org.getPublicId());
            item.put("name", org.getName());
            item.put("owner", "owner".equalsIgnoreCase(m.getStatus()));
            item.put("permissions", perms);
            result.add(item);
        }
        return result;
    }

    @Transactional
    public Map<String, Object> createOrganization(String name) {
        if (name == null || name.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Organization name is required.");
        }
        String userId = TenantContext.userId();
        if (userId == null) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Authentication required.");
        }
        User user = users.selectById(userId);
        if (user == null) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Authentication required.");
        }
        Organization org = new Organization();
        org.setId(UUID.randomUUID().toString());
        org.setName(name.trim());
        org.setPublicId(slugify(name) + "-" + UUID.randomUUID().toString().substring(0, 6));
        org.setCurrency("USD");
        org.setUnitSystem("metric");
        org.setTimezone("UTC");
        org.setDateFormat("YYYY-MM-DD");
        org.setAccountType("business");
        org.setStatus("active");
        org.setInsertedAt(LocalDateTime.now());
        org.setUpdatedAt(LocalDateTime.now());
        organizations.insert(org);

        UserOrganization membership = new UserOrganization();
        membership.setId(UUID.randomUUID().toString());
        membership.setUserId(user.getId());
        membership.setOrganizationId(org.getId());
        membership.setStatus("active");
        membership.setInsertedAt(LocalDateTime.now());
        membership.setUpdatedAt(LocalDateTime.now());
        memberships.insert(membership);
        return Map.of("data", Map.of("type", "organization", "id", org.getId(),
                "attributes", Map.of("name", org.getName(), "public_id", org.getPublicId(),
                        "currency", org.getCurrency(), "status", org.getStatus())));
    }

    public Map<String, Object> currentUser() {
        String userId = TenantContext.userId();
        if (userId == null) throw new ApiException(HttpStatus.UNAUTHORIZED, "Authentication required.");
        User user = users.selectById(userId);
        if (user == null) throw new ApiException(HttpStatus.UNAUTHORIZED, "Authentication required.");
        return Map.of("id", user.getId(), "email", user.getEmail(),
                "username", user.getUsername() == null ? "" : user.getUsername(),
                "is_super_admin", Boolean.TRUE.equals(user.getSuperAdmin()),
                "organizations", organizationsFor(user));
    }

    private static String slugify(String value) {
        return value.toLowerCase().replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
    }

    public BCryptPasswordEncoder encoder() { return encoder; }
}
