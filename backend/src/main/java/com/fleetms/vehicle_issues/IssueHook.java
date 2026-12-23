package com.fleetms.vehicle_issues;

import com.fleetms.common.TenantContext;
import com.fleetms.jsonapi.ResourceHook;
import com.fleetms.vehicle_issues.mapper.IssueMapper;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import org.springframework.stereotype.Component;

/** Issue numbering and status transition timestamps. */
@Component
public class IssueHook implements ResourceHook {
    private final IssueMapper mapper;

    public IssueHook(IssueMapper mapper) { this.mapper = mapper; }

    @Override
    public String resourceType() { return "issue"; }

    @Override
    public void beforeCreate(Map<String, Object> attributes) {
        if (attributes.get("issue_number") == null) {
            Long next = mapper.nextIssueNumber(TenantContext.orgId());
            attributes.put("issue_number", next == null ? 1L : next);
        }
        attributes.putIfAbsent("status", "Open");
        attributes.putIfAbsent("reported_at", LocalDateTime.now(ZoneOffset.UTC));
    }

    @Override
    public void afterUpdate(String id, Map<String, Object> changes) {
        String status = changes.get("status") == null ? "" : changes.get("status").toString();
        if ("Resolved".equalsIgnoreCase(status)) {
            mapper.markResolved(id, TenantContext.orgId(), LocalDateTime.now(ZoneOffset.UTC));
        } else if ("Closed".equalsIgnoreCase(status)) {
            mapper.markClosed(id, TenantContext.orgId(), LocalDateTime.now(ZoneOffset.UTC));
        }
    }
}
