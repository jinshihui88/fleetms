package com.fleetms.inspections;

import com.fleetms.common.TenantContext;
import com.fleetms.inspections.mapper.InspectionMapper;
import com.fleetms.jsonapi.ResourceHook;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import org.springframework.stereotype.Component;

/** Finalizes a submitted inspection and completes its pending assignment. */
@Component
public class InspectionHook implements ResourceHook {
    private final InspectionMapper mapper;

    public InspectionHook(InspectionMapper mapper) { this.mapper = mapper; }

    @Override
    public String resourceType() { return "inspection"; }

    @Override
    public void beforeCreate(Map<String, Object> attributes) {
        attributes.putIfAbsent("status", "Submitted");
        attributes.putIfAbsent("submitted_at", LocalDateTime.now(ZoneOffset.UTC));
    }

    @Override
    public void afterCreate(String id, Map<String, Object> attributes) {
        if (attributes.get("result") != null) {
            mapper.completeAssignments(id, TenantContext.orgId(), LocalDateTime.now(ZoneOffset.UTC));
        }
    }
}
