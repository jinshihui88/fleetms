package com.fleetms.inspections.mapper;

import java.time.LocalDateTime;
import org.apache.ibatis.annotations.Param;

public interface InspectionMapper {
    int completeAssignments(@Param("inspectionId") String inspectionId, @Param("orgId") String orgId,
                            @Param("at") LocalDateTime at);
}
