package com.fleetms.jsonapi;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import com.fleetms.jsonapi.mapper.ActionMapper;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Public JSON:API surface mounted at /api/v1, compatible with AshJsonApi and the Flutter client. */
@RestController
@RequestMapping(value = "/api/v1", produces = {"application/json", "application/vnd.api+json"})
public class JsonApiController {
    private final DynamicRecordService records;
    private final ResourceRegistry registry;
    private final ActionMapper actions;

    public JsonApiController(DynamicRecordService records, ResourceRegistry registry, ActionMapper actions) {
        this.records = records;
        this.registry = registry;
        this.actions = actions;
    }

    @GetMapping("/{path}")
    public Map<String, Object> list(@PathVariable String path,
                                    @RequestParam Map<String, String> query) {
        return records.list(registry.resolveType(path), query);
    }

    @GetMapping("/{path}/{id}")
    public Map<String, Object> get(@PathVariable String path, @PathVariable String id) {
        return records.get(registry.resolveType(path), id);
    }

    @PostMapping("/{path}")
    public ResponseEntity<Map<String, Object>> create(@PathVariable String path,
                                                      @RequestBody Map<String, Object> body) {
        String type = registry.resolveType(path);
        Map<String, Object> data = dataNode(body, type);
        @SuppressWarnings("unchecked")
        Map<String, Object> attributes = data.get("attributes") instanceof Map<?, ?> a
                ? (Map<String, Object>) a : Map.of();
        @SuppressWarnings("unchecked")
        Map<String, Object> relationships = data.get("relationships") instanceof Map<?, ?> r
                ? (Map<String, Object>) r : Map.of();
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(records.create(type, attributes, relationships));
    }

    @PatchMapping("/{path}/{id}")
    public Map<String, Object> update(@PathVariable String path, @PathVariable String id,
                                      @RequestBody Map<String, Object> body) {
        String type = registry.resolveType(path);
        Map<String, Object> data = dataNode(body, type);
        @SuppressWarnings("unchecked")
        Map<String, Object> attributes = data.get("attributes") instanceof Map<?, ?> a
                ? (Map<String, Object>) a : Map.of();
        @SuppressWarnings("unchecked")
        Map<String, Object> relationships = data.get("relationships") instanceof Map<?, ?> r
                ? (Map<String, Object>) r : Map.of();
        return records.update(type, id, attributes, relationships);
    }

    @DeleteMapping("/{path}/{id}")
    public ResponseEntity<Void> delete(@PathVariable String path, @PathVariable String id) {
        records.delete(registry.resolveType(path), id);
        return ResponseEntity.noContent().build();
    }

    // --- Ash custom action endpoints exposed by the Bruno collection ---

    @PostMapping("/{path}/{id}/restore")
    public Map<String, Object> restore(@PathVariable String path, @PathVariable String id) {
        return records.restore(registry.resolveType(path), id);
    }

    @PostMapping("/{path}/{id}/status")
    public Map<String, Object> changeStatus(@PathVariable String path, @PathVariable String id,
                                            @RequestBody Map<String, Object> body) {
        String type = registry.resolveType(path);
        Object status = body.get("status") != null ? body.get("status") : body.get("data");
        return records.update(type, id, Map.of("status", String.valueOf(status)), Map.of());
    }

    @PostMapping("/work-orders/{id}/start")
    public Map<String, Object> startWorkOrder(@PathVariable String id) {
        return records.update("work-order", id,
                Map.of("status", "In Progress", "started_at", java.time.LocalDateTime.now(java.time.ZoneOffset.UTC)), Map.of());
    }

    @PostMapping("/work-orders/{id}/complete")
    public Map<String, Object> completeWorkOrder(@PathVariable String id) {
        return records.update("work-order", id, Map.of("status", "Completed"), Map.of());
    }

    @PostMapping("/work-orders/{id}/reopen")
    public Map<String, Object> reopenWorkOrder(@PathVariable String id) {
        java.util.Map<String, Object> changes = new java.util.LinkedHashMap<>();
        changes.put("status", "Open");
        changes.put("completed_at", null);
        return records.update("work-order", id, changes, Map.of());
    }

    @PostMapping("/issues/{id}/resolve")
    public Map<String, Object> resolveIssue(@PathVariable String id) {
        return records.update("issue", id, Map.of("status", "Resolved"), Map.of());
    }

    @PostMapping("/issues/{id}/close")
    public Map<String, Object> closeIssue(@PathVariable String id) {
        return records.update("issue", id, Map.of("status", "Closed"), Map.of());
    }

    @PostMapping("/issues/{id}/reopen")
    public Map<String, Object> reopenIssue(@PathVariable String id) {
        java.util.Map<String, Object> changes = new java.util.LinkedHashMap<>();
        changes.put("status", "Open");
        changes.put("resolved_at", null);
        changes.put("closed_at", null);
        return records.update("issue", id, changes, Map.of());
    }

    @PostMapping("/notifications/{id}/read")
    public Map<String, Object> markRead(@PathVariable String id) {
        return records.update("notification", id, Map.of("read_at", java.time.LocalDateTime.now(java.time.ZoneOffset.UTC)), Map.of());
    }

    @PostMapping("/renewals/{id}/mark-renewed")
    public Map<String, Object> markRenewed(@PathVariable String id) {
        return records.update("vehicle-renewal", id,
                Map.of("last_completed_date", LocalDate.now().toString()), Map.of());
    }

    @PostMapping("/service-reminders/{id}/snooze")
    public Map<String, Object> snoozeReminder(@PathVariable String id,
                                              @RequestBody(required = false) Map<String, Object> body) {
        int days = body != null && body.get("days") instanceof Number n ? n.intValue() : 7;
        String nextDue = LocalDate.now().plusDays(days).toString();
        return records.update("service-reminder", id, Map.of("next_due_date", nextDue), Map.of());
    }

    @PostMapping("/service-reminders/{id}/reset")
    public Map<String, Object> resetReminder(@PathVariable String id) {
        return records.update("service-reminder", id,
                Map.of("last_completed_date", LocalDate.now().toString(),
                        "next_due_date", LocalDate.now().plusDays(30).toString()), Map.of());
    }

    @PostMapping("/part-stocks/{id}/adjust")
    public Map<String, Object> adjustStock(@PathVariable String id,
                                           @RequestBody Map<String, Object> body) {
        Object delta = body.get("quantity") != null ? body.get("quantity") : body.get("delta");
        if (delta == null) throw new ApiException(HttpStatus.BAD_REQUEST, "quantity is required.");
        actions.adjustStock(id, requireOrg(), new BigDecimal(String.valueOf(delta)));
        return records.get("part-stock", id);
    }

    @GetMapping("/roles/{id}/permissions")
    public Map<String, Object> rolePermissions(@PathVariable String id) {
        return Map.of("data", actions.rolePermissions(id, requireOrg()));
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> dataNode(Map<String, Object> body, String expectedType) {
        if (!(body.get("data") instanceof Map<?, ?> data)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "JSON:API document must contain a 'data' object.");
        }
        Object type = data.get("type");
        if (type != null && !expectedType.equals(type)) {
            throw new ApiException(HttpStatus.CONFLICT, "Resource type mismatch: " + type);
        }
        return (Map<String, Object>) data;
    }

    private String requireOrg() {
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "x-organization header is required.");
        return org;
    }
}
