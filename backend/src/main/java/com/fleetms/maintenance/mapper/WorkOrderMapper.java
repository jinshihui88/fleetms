package com.fleetms.maintenance.mapper;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;

public interface WorkOrderMapper {
    Long nextWorkOrderNumber(@Param("orgId") String orgId);

    int markCompleted(@Param("id") String id, @Param("orgId") String orgId, @Param("at") LocalDateTime at);

    List<Map<String, Object>> vehicleReadings(@Param("workOrderId") String workOrderId,
                                              @Param("orgId") String orgId);

    int raiseVehicleMileage(@Param("vehicleId") String vehicleId, @Param("orgId") String orgId,
                            @Param("mileage") BigDecimal mileage);

    int raiseVehicleHours(@Param("vehicleId") String vehicleId, @Param("orgId") String orgId,
                          @Param("hours") BigDecimal hours);

    List<Map<String, Object>> partUsage(@Param("workOrderId") String workOrderId,
                                        @Param("orgId") String orgId);

    int consumeStock(@Param("partId") String partId, @Param("orgId") String orgId,
                     @Param("quantity") BigDecimal quantity);
}
