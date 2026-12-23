package com.fleetms.reports.mapper;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;

public interface ReportMapper {
    List<Map<String, Object>> maintenance(@Param("orgId") String orgId);

    List<Map<String, Object>> costOfOwnership(@Param("orgId") String orgId);

    List<Map<String, Object>> fuel(@Param("orgId") String orgId);

    List<Map<String, Object>> roster(@Param("orgId") String orgId);

    int insertVehicle(@Param("id") String id,
                      @Param("orgId") String orgId,
                      @Param("name") String name,
                      @Param("licensePlate") String licensePlate,
                      @Param("vin") String vin,
                      @Param("chassisNumber") String chassisNumber,
                      @Param("modelCode") String modelCode,
                      @Param("category") String category,
                      @Param("type") String type,
                      @Param("status") String status,
                      @Param("year") Long year,
                      @Param("mileage") BigDecimal mileage,
                      @Param("notes") String notes,
                      @Param("now") LocalDateTime now);
}
