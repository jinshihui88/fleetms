package com.fleetms.fuel_management;

import com.fleetms.common.TenantContext;
import com.fleetms.fuel_management.mapper.FuelEntryMapper;
import com.fleetms.jsonapi.ResourceHook;
import java.math.BigDecimal;
import java.util.Map;
import org.springframework.stereotype.Component;

/** Keeps the vehicle odometer in sync with the highest recorded fuel-up reading. */
@Component
public class FuelEntryHook implements ResourceHook {
    private final FuelEntryMapper mapper;

    public FuelEntryHook(FuelEntryMapper mapper) { this.mapper = mapper; }

    @Override
    public String resourceType() { return "fuel-entry"; }

    @Override
    public void afterCreate(String id, Map<String, Object> attributes) {
        syncMileage(attributes);
    }

    @Override
    public void afterUpdate(String id, Map<String, Object> changes) {
        syncMileage(changes);
    }

    private void syncMileage(Map<String, Object> data) {
        Object odometer = data.get("odometer");
        Object vehicleId = data.get("vehicle_id");
        if (vehicleId == null || odometer == null) return;
        BigDecimal value = odometer instanceof BigDecimal bd ? bd : new BigDecimal(String.valueOf(odometer));
        mapper.raiseVehicleMileage(String.valueOf(vehicleId), TenantContext.orgId(), value);
    }
}
