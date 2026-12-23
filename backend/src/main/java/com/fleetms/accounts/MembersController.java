package com.fleetms.accounts;

import com.fleetms.accounts.entity.UserOrganization;
import com.fleetms.accounts.mapper.UserMapper;
import com.fleetms.accounts.mapper.UserOrganizationMapper;
import com.fleetms.common.ApiException;
import com.fleetms.common.JsonApi;
import com.fleetms.common.TenantContext;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Compatible with the original FleetmsWeb.ApiMembersController routes. */
@RestController
@RequestMapping("/api/v1/members")
public class MembersController {
    private final UserOrganizationMapper memberships;
    private final UserMapper users;
    private final AuthService authService;

    public MembersController(UserOrganizationMapper memberships, UserMapper users, AuthService authService) {
        this.memberships = memberships;
        this.users = users;
        this.authService = authService;
    }

    @GetMapping
    public Map<String, Object> index() {
        String orgId = requireOrg();
        List<Map<String, Object>> data = memberships.findByOrganizationId(orgId).stream()
                .map(this::resource).toList();
        return JsonApi.collection(data, Map.of("total", data.size()), null);
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> create(@RequestBody Map<String, Object> body) {
        String orgId = requireOrg();
        String email = body.get("email") == null ? null : String.valueOf(body.get("email"));
        if (email == null || email.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Email is required.");
        }
        var user = users.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "No user found for this email."));
        UserOrganization membership = new UserOrganization();
        membership.setId(UUID.randomUUID().toString());
        membership.setUserId(user.getId());
        membership.setOrganizationId(orgId);
        membership.setStatus("active");
        membership.setInsertedAt(LocalDateTime.now());
        membership.setUpdatedAt(LocalDateTime.now());
        memberships.insert(membership);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("data", resource(membership)));
    }

    @PostMapping("/{id}/suspend")
    public Map<String, Object> suspend(@PathVariable String id) {
        return setStatus(id, "suspended");
    }

    @PostMapping("/{id}/reactivate")
    public Map<String, Object> reactivate(@PathVariable String id) {
        return setStatus(id, "active");
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable String id) {
        UserOrganization membership = findMembership(id);
        memberships.deleteById(membership.getId());
        return ResponseEntity.noContent().build();
    }

    private Map<String, Object> setStatus(String id, String status) {
        UserOrganization membership = findMembership(id);
        membership.setStatus(status);
        membership.setUpdatedAt(LocalDateTime.now());
        memberships.updateById(membership);
        return Map.of("data", resource(membership));
    }

    private UserOrganization findMembership(String id) {
        String orgId = requireOrg();
        UserOrganization membership = memberships.selectById(id);
        if (membership == null || !orgId.equals(membership.getOrganizationId())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Membership not found.");
        }
        return membership;
    }

    private Map<String, Object> resource(UserOrganization m) {
        var user = users.selectById(m.getUserId());
        Map<String, Object> attrs = new LinkedHashMap<>();
        attrs.put("status", m.getStatus());
        attrs.put("user_id", m.getUserId());
        attrs.put("organization_id", m.getOrganizationId());
        attrs.put("email", user == null ? null : user.getEmail());
        attrs.put("username", user == null ? null : user.getUsername());
        return JsonApi.resource("user-organization", m.getId(), attrs, null);
    }

    private String requireOrg() {
        String orgId = TenantContext.orgId();
        if (orgId == null) throw new ApiException(HttpStatus.FORBIDDEN, "x-organization header is required.");
        return orgId;
    }
}
