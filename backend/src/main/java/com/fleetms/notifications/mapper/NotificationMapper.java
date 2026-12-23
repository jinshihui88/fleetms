package com.fleetms.notifications.mapper;

import java.time.LocalDateTime;
import org.apache.ibatis.annotations.Param;

public interface NotificationMapper {
    int insertNotification(@Param("id") String id,
                           @Param("orgId") String orgId,
                           @Param("recipientId") String recipientId,
                           @Param("type") String type,
                           @Param("title") String title,
                           @Param("body") String body,
                           @Param("path") String path,
                           @Param("now") LocalDateTime now);

    int unreadCount(@Param("orgId") String orgId, @Param("recipientId") String recipientId);
}
