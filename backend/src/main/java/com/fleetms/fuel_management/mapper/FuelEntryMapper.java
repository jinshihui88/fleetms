package com.fleetms.fuel_management.mapper;

import java.math.BigDecimal;
import org.apache.ibatis.annotations.Param;

public interface FuelEntryMapper {
    int raiseVehicleMileage(@Param("vehicleId") String vehicleId, @Param("orgId") String orgId,
                            @Param("odometer") BigDecimal odometer);
}
