package com.fleetms.security;

import com.fleetms.accounts.entity.Organization;
import com.fleetms.accounts.entity.Permission;
import com.fleetms.accounts.entity.User;
import com.fleetms.accounts.mapper.ApiKeyMapper;
import com.fleetms.accounts.mapper.OrganizationMapper;
import com.fleetms.accounts.mapper.PermissionMapper;
import com.fleetms.accounts.mapper.RolePermissionMapper;
import com.fleetms.accounts.mapper.UserMapper;
import com.fleetms.accounts.mapper.UserOrganizationMapper;
import com.fleetms.accounts.mapper.UserRoleMapper;
import com.fleetms.common.TenantContext;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Authenticates either a user JWT or a long-lived API key, both in Authorization: Bearer. */
@Component
public class JwtAuthFilter extends OncePerRequestFilter {
    private final JwtService jwtService;
    private final UserMapper users;
    private final ApiKeyMapper apiKeys;
    private final OrganizationMapper organizations;
    private final UserOrganizationMapper memberships;
    private final UserRoleMapper userRoles;
    private final RolePermissionMapper rolePermissions;
    private final PermissionMapper permissions;
    private final RedisTemplate<String, Object> redis;

    public JwtAuthFilter(JwtService jwtService, UserMapper users, ApiKeyMapper apiKeys,
                         OrganizationMapper organizations, UserOrganizationMapper memberships,
                         UserRoleMapper userRoles, RolePermissionMapper rolePermissions,
                         PermissionMapper permissions, RedisTemplate<String, Object> redis) {
        this.jwtService = jwtService;
        this.users = users;
        this.apiKeys = apiKeys;
        this.organizations = organizations;
        this.memberships = memberships;
        this.userRoles = userRoles;
        this.rolePermissions = rolePermissions;
        this.permissions = permissions;
        this.redis = redis;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        String header = request.getHeader(HttpHeaders.AUTHORIZATION);
        String orgHeader = request.getHeader("x-organization");
        Organization org = null;
        if (orgHeader != null && !orgHeader.isBlank()) {
            org = organizations.findByPublicIdOrId(orgHeader).orElse(null);
            if (org == null || !"active".equalsIgnoreCase(org.getStatus())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json");
                response.getWriter().write("{\"errors\":[{\"status\":\"403\",\"code\":\"FORBIDDEN\",\"detail\":\"Unknown or suspended organization.\"}]}");
                return;
            }
            TenantContext.setOrg(org.getId(), org.getPublicId());
        }

        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7).trim();
            User user = resolveUser(token);
            if (user != null) {
                Set<String> perms = org == null ? Set.of() : permissionsFor(user.getId(), org.getId());
                TenantContext.setUser(user.getId(), perms);
                SecurityUser principal = new SecurityUser(user, List.copyOf(perms));
                SecurityContextHolder.getContext().setAuthentication(
                        new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
            }
        }
        try {
            chain.doFilter(request, response);
        } finally {
            TenantContext.clear();
            SecurityContextHolder.clearContext();
        }
    }

    private User resolveUser(String token) {
        try {
            String subject = jwtService.parse(token).getSubject();
            return users.selectById(subject);
        } catch (JwtException | IllegalArgumentException ignored) {
            // Fall through to API key authentication (AshAuthentication API key compatibility).
        }
        byte[] hash = sha256(token);
        String cacheKey = "apikey:" + hex(hash);
        try {
            Object cached = redis.opsForValue().get(cacheKey);
            if (cached instanceof String userId) {
                return users.selectById(userId);
            }
        } catch (RuntimeException ignored) {
            // Redis outage must not break API key authentication.
        }
        return apiKeys.findOptionalByHash(hash)
                .filter(key -> key.getExpiresAt() == null || key.getExpiresAt().isAfter(LocalDateTime.now()))
                .map(key -> users.selectById(key.getUserId()))
                .map(user -> {
                    try {
                        redis.opsForValue().set(cacheKey, user.getId());
                    } catch (RuntimeException ignored) {
                        // Best-effort cache write.
                    }
                    return user;
                })
                .orElse(null);
    }

    private Set<String> permissionsFor(String userId, String orgId) {
        String cacheKey = "perms:" + orgId + ":" + userId;
        try {
            Object cached = redis.opsForValue().get(cacheKey);
            if (cached instanceof Collection<?> set) {
                Set<String> result = new HashSet<>();
                set.forEach(v -> result.add(String.valueOf(v)));
                return result;
            }
        } catch (RuntimeException ignored) {
            // Proceed with database lookup.
        }
        Set<String> perms = new HashSet<>();
        boolean active = memberships.findByUserIdAndOrganizationId(userId, orgId)
                .map(m -> "active".equalsIgnoreCase(m.getStatus())).orElse(false);
        if (active) {
            List<String> roleIds = userRoles.findRoleIds(userId, orgId);
            if (!roleIds.isEmpty()) {
                Map<String, String> names = new HashMap<>();
                for (Permission permission : permissions.selectList(null)) {
                    names.put(permission.getId(), permission.getName());
                }
                rolePermissions.findByRoleIds(roleIds).forEach(rp -> {
                    String name = names.get(rp.getPermissionId());
                    if (name != null) perms.add(name);
                });
            }
        }
        try {
            redis.opsForValue().set(cacheKey, perms);
        } catch (RuntimeException ignored) {
            // Cache write is best-effort.
        }
        return perms;
    }

    public static byte[] sha256(String value) {
        try {
            return MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
        } catch (Exception ex) {
            throw new IllegalStateException("SHA-256 unavailable", ex);
        }
    }

    private static String hex(byte[] bytes) {
        StringBuilder sb = new StringBuilder(bytes.length * 2);
        for (byte b : bytes) sb.append(String.format("%02x", b));
        return sb.toString();
    }
}
