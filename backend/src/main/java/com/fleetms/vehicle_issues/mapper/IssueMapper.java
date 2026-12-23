package com.fleetms.vehicle_issues.mapper;

import java.time.LocalDateTime;
import org.apache.ibatis.annotations.Param;

public interface IssueMapper {
    Long nextIssueNumber(@Param("orgId") String orgId);

    int markResolved(@Param("id") String id, @Param("orgId") String orgId, @Param("at") LocalDateTime at);

    int markClosed(@Param("id") String id, @Param("orgId") String orgId, @Param("at") LocalDateTime at);
}
