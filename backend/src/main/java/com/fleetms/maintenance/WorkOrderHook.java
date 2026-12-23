package com.fleetms.maintenance;

import com.fleetms.common.TenantContext;
import com.fleetms.jsonapi.ResourceHook;
import com.fleetms.maintenance.mapper.WorkOrderMapper;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import org.springframework.stereotype.Component;

/** Work order numbering and completion effects (vehicle mileage + part stock consumption). */
@Component
public class WorkOrderHook implements ResourceHook {
    private final WorkOrderMapper mapper;

    public WorkOrderHook(WorkOrderMapper mapper) {
        this.mapper = mapper;
    }

    @Override
    public String resourceType() { return "work-order"; }

    @Override
    public void beforeCreate(Map<String, Object> attributes) {
        if (attributes.get("work_order_number") == null) {
            Long next = mapper.nextWorkOrderNumber(TenantContext.orgId());
            attributes.put("work_order_number", next == null ? 1L : next);
        }
        if (attributes.get("status") == null) attributes.put("status", "Open");
        if (attributes.get("issued_at") == null) {
            attributes.put("issued_at", LocalDateTime.now(ZoneOffset.UTC));
        }
    }

    @Override
    public void afterUpdate(String id, Map<String, Object> changes) {
        if (!"Completed".equalsIgnoreCase(String.valueOf(changes.get("status")))) return;
        String orgId = TenantContext.orgId();
        if (changes.get("completed_at") == null) {
            mapper.markCompleted(id, orgId, LocalDateTime.now(ZoneOffset.UTC));
        }
        applyCompletionEffects(id, orgId);
    }

    private void applyCompletionEffects(String workOrderId, String orgId) {
        // Highest recorded odometer/hours on the work order becomes the vehicle's current reading.
        for (Map<String, Object> reading : mapper.vehicleReadings(workOrderId, orgId)) {
            String vehicleId = String.valueOf(reading.get("vehicle_id"));
            BigDecimal mileage = toDecimal(reading.get("mileage"));
            BigDecimal hours = toDecimal(reading.get("hours"));
            if (mileage != null) mapper.raiseVehicleMileage(vehicleId, orgId, mileage);
            if (hours != null) mapper.raiseVehicleHours(vehicleId, orgId, hours);
        }
        // Consume stock for parts recorded on this work order's service tasks.
        for (Map<String, Object> usage : mapper.partUsage(workOrderId, orgId)) {
            String partId = String.valueOf(usage.get("part_id"));
            BigDecimal quantity = toDecimal(usage.get("quantity"));
            if (partId != null && quantity != null) mapper.consumeStock(partId, orgId, quantity);
        }
    }

    private static BigDecimal toDecimal(Object value) {
        if (value == null) return null;
        if (value instanceof BigDecimal bd) return bd;
        return new BigDecimal(String.valueOf(value));
    }
}
