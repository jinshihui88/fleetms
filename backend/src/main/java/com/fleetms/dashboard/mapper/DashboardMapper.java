package com.fleetms.dashboard.mapper;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;

public interface DashboardMapper {
    Map<String, Object> summary(@Param("orgId") String orgId,
                               @Param("since") LocalDateTime since,
                               @Param("sinceDate") LocalDate sinceDate,
                               @Param("soon") LocalDate soon,
                               @Param("due") LocalDate due);

    List<Map<String, Object>> openIssuesByMonth(@Param("orgId") String orgId,
                                               @Param("start") LocalDateTime start,
                                               @Param("end") LocalDateTime end);

    List<Map<String, Object>> openIssuesByPriority(@Param("orgId") String orgId);

    List<Map<String, Object>> fleetStatus(@Param("orgId") String orgId);

    List<Map<String, Object>> dueReminders(@Param("orgId") String orgId, @Param("soon") LocalDate soon);

    List<Map<String, Object>> dueRenewals(@Param("orgId") String orgId, @Param("due") LocalDate due);

    List<Map<String, Object>> recentIssues(@Param("orgId") String orgId);

    List<Map<String, Object>> lowStock(@Param("orgId") String orgId);
}
