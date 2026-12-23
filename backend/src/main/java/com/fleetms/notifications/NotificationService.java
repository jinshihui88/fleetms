package com.fleetms.notifications;

import com.fleetms.notifications.mapper.NotificationMapper;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.UUID;
import org.springframework.stereotype.Service;

@Service
public class NotificationService {
    private final NotificationMapper mapper;

    public NotificationService(NotificationMapper mapper) { this.mapper = mapper; }

    public void notify(String orgId, String recipientId, String type, String title, String body, String path) {
        mapper.insertNotification(UUID.randomUUID().toString(), orgId, recipientId, type, title, body, path,
                LocalDateTime.now(ZoneOffset.UTC));
    }

    public Map<String, Object> unreadCount(String orgId, String userId) {
        return Map.of("count", mapper.unreadCount(orgId, userId));
    }
}
