package com.fleetms.accounts;

import com.fleetms.accounts.entity.Role;
import com.fleetms.accounts.entity.User;
import com.fleetms.accounts.entity.UserOrganization;
import com.fleetms.accounts.entity.UserProfile;
import com.fleetms.accounts.mapper.RoleMapper;
import com.fleetms.accounts.mapper.UserMapper;
import com.fleetms.accounts.mapper.UserOrganizationMapper;
import com.fleetms.accounts.mapper.UserProfileMapper;
import com.fleetms.accounts.mapper.UserRoleMapper;
import com.fleetms.common.ApiException;
import com.fleetms.common.JsonApi;
import com.fleetms.common.TenantContext;
import java.time.LocalDateTime;
import java.util.ArrayList;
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
    private final UserProfileMapper profiles;
    private final UserRoleMapper userRoles;
    private final RoleMapper roles;
    private final AuthService authService;

    public MembersController(UserOrganizationMapper memberships, UserMapper users, UserProfileMapper profiles,
                             UserRoleMapper userRoles, RoleMapper roles, AuthService authService) {
        this.memberships = memberships;
        this.users = users;
        this.profiles = profiles;
        this.userRoles = userRoles;
        this.roles = roles;
        this.authService = authService;
    }

    @GetMapping
    public Map<String, Object> index() {
        String orgId = requireOrg();
        List<Map<String, Object>> data = memberships.findByOrganizationId(orgId).stream()
                .map(this::resource).toList();
        return JsonApi.collection(data, Map.of("total", data.size()), null);
    }

    /** 成员详情：账号信息 + 本组织内的个人资料 + 已分配角色。 */
    @GetMapping("/{id}")
    public Map<String, Object> show(@PathVariable String id) {
        UserOrganization membership = findMembership(id);
        return JsonApi.single("user-organization", membership.getId(), detailAttributes(membership), null);
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> create(@RequestBody Map<String, Object> body) {
        String orgId = requireOrg();
        String email = body.get("email") == null ? null : String.valueOf(body.get("email"));
        if (email == null || email.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "邮箱不能为空。");
        }
        var user = users.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "未找到该邮箱对应的用户。"));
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
            throw new ApiException(HttpStatus.NOT_FOUND, "未找到该成员关系。");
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

    private Map<String, Object> detailAttributes(UserOrganization m) {
        User user = users.selectById(m.getUserId());
        String orgId = m.getOrganizationId();
        Map<String, Object> attrs = new LinkedHashMap<>();
        attrs.put("status", m.getStatus());
        attrs.put("user_id", m.getUserId());
        attrs.put("organization_id", orgId);
        attrs.put("email", user == null ? null : user.getEmail());
        attrs.put("username", user == null ? null : user.getUsername());
        attrs.put("is_super_admin", user != null && Boolean.TRUE.equals(user.getSuperAdmin()));
        attrs.put("confirmed_at", user == null ? null : iso(user.getConfirmedAt()));
        attrs.put("inserted_at", iso(m.getInsertedAt()));
        attrs.put("updated_at", iso(m.getUpdatedAt()));

        UserProfile profile = profiles.findByUserIdAndOrganizationId(m.getUserId(), orgId).orElse(null);
        attrs.put("profile", profile == null ? null : profileMap(profile));

        List<String> roleIds = userRoles.findRoleIds(m.getUserId(), orgId);
        List<Map<String, Object>> memberRoles = new ArrayList<>();
        if (!roleIds.isEmpty()) {
            for (Role role : roles.selectBatchIds(roleIds)) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("id", role.getId());
                item.put("name", role.getName());
                item.put("description", role.getDescription());
                item.put("is_system", Boolean.TRUE.equals(role.getIsSystem()));
                memberRoles.add(item);
            }
        }
        attrs.put("roles", memberRoles);
        return attrs;
    }

    private Map<String, Object> profileMap(UserProfile p) {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("id", p.getId());
        map.put("first_name", p.getFirstName());
        map.put("last_name", p.getLastName());
        map.put("other_name", p.getOtherName());
        map.put("date_of_birth", p.getDateOfBirth() == null ? null : p.getDateOfBirth().toString());
        map.put("phone_number", p.getPhoneNumber());
        map.put("secondary_phone_number", p.getSecondaryPhoneNumber());
        map.put("address", p.getAddress());
        map.put("city", p.getCity());
        map.put("state", p.getState());
        map.put("postal_code", p.getPostalCode());
        map.put("profile_photo", p.getProfilePhoto());
        return map;
    }

    private static String iso(LocalDateTime value) {
        return value == null ? null : value.toInstant(java.time.ZoneOffset.UTC).toString();
    }

    private String requireOrg() {
        String orgId = TenantContext.orgId();
        if (orgId == null) throw new ApiException(HttpStatus.FORBIDDEN, "缺少 x-organization 请求头。");
        return orgId;
    }
}
