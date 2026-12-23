package com.fleetms.jobs.mapper;

import java.time.LocalDate;
import org.apache.ibatis.annotations.Param;

public interface SchedulerMapper {
    int countDueReminders(@Param("orgId") String orgId, @Param("date") LocalDate date);

    int countDueRenewals(@Param("orgId") String orgId, @Param("date") LocalDate date);
}
