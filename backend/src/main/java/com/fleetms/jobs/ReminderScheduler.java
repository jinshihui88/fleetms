package com.fleetms.jobs;

import com.fleetms.accounts.entity.UserOrganization;
import com.fleetms.accounts.mapper.OrganizationMapper;
import com.fleetms.accounts.mapper.UserOrganizationMapper;
import com.fleetms.jobs.mapper.SchedulerMapper;
import com.fleetms.notifications.NotificationService;
import java.time.LocalDate;
import java.util.List;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Daily sweep for due service reminders, renewals and inspection assignments. */
@Component
@ConditionalOnProperty(name = "fleetms.scheduler.enabled", havingValue = "true", matchIfMissing = true)
public class ReminderScheduler {
    private final OrganizationMapper organizations;
    private final UserOrganizationMapper memberships;
    private final SchedulerMapper schedulerMapper;
    private final NotificationService notifications;
    private final RedisTemplate<String, Object> redis;

    public ReminderScheduler(OrganizationMapper organizations, UserOrganizationMapper memberships,
                             SchedulerMapper schedulerMapper, NotificationService notifications,
                             RedisTemplate<String, Object> redis) {
        this.organizations = organizations;
        this.memberships = memberships;
        this.schedulerMapper = schedulerMapper;
        this.notifications = notifications;
        this.redis = redis;
    }

    @Scheduled(cron = "0 0 6 * * *")
    public void dueDigest() {
        LocalDate today = LocalDate.now();
        for (String orgId : organizations.findActiveIds()) {
            String key = "fleetms:digest:" + orgId + ":" + today;
            try {
                if (Boolean.FALSE.equals(redis.opsForValue().setIfAbsent(key, true,
                        java.time.Duration.ofDays(1)))) continue;
            } catch (RuntimeException ignored) {
                // Continue without dedupe if Redis is unavailable.
            }
            List<String> recipients = memberships.findByOrganizationId(orgId).stream()
                    .filter(m -> "active".equalsIgnoreCase(m.getStatus()))
                    .map(UserOrganization::getUserId)
                    .toList();
            if (recipients.isEmpty()) continue;

            int reminders = schedulerMapper.countDueReminders(orgId, today.plusDays(14));
            int renewals = schedulerMapper.countDueRenewals(orgId, today.plusDays(30));
            if (reminders > 0) {
                recipients.forEach(user -> notifications.notify(orgId, user, "due_digest",
                        "Service reminders due", reminders + " scheduled service(s) coming due.",
                        "/o/" + orgId + "/service-reminders"));
            }
            if (renewals > 0) {
                recipients.forEach(user -> notifications.notify(orgId, user, "renewal_digest",
                        "Renewals due", renewals + " vehicle renewal(s) coming due.",
                        "/o/" + orgId + "/renewals"));
            }
        }
    }
}
