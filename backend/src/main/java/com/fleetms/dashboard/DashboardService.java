package com.fleetms.dashboard;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import com.fleetms.dashboard.mapper.DashboardMapper;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

/** Fleet dashboard aggregates, cached per organization in Redis for 60 seconds. */
@Service
public class DashboardService {
    private final DashboardMapper mapper;
    private final RedisTemplate<String, Object> redis;

    public DashboardService(DashboardMapper mapper, RedisTemplate<String, Object> redis) {
        this.mapper = mapper;
        this.redis = redis;
    }

    public Map<String, Object> summary() {
        String org = requireOrg();
        String key = "fleetms:dashboard:" + org;
        try {
            Object cached = redis.opsForValue().get(key);
            if (cached instanceof Map<?, ?> map) {
                @SuppressWarnings("unchecked")
                Map<String, Object> result = (Map<String, Object>) map;
                return result;
            }
        } catch (RuntimeException ignored) {
            // Compute directly when Redis is unavailable.
        }
        Map<String, Object> data = compute(org);
        try {
            redis.opsForValue().set(key, data, java.time.Duration.ofSeconds(60));
        } catch (RuntimeException ignored) {
            // Best-effort cache write.
        }
        return data;
    }

    private Map<String, Object> compute(String org) {
        LocalDate today = LocalDate.now();
        Map<String, Object> counts = mapper.summary(org,
                LocalDateTime.now().minusDays(30), today.minusDays(30),
                today.plusDays(14), today.plusDays(30));
        Map<String, Object> summary = new LinkedHashMap<>();
        summary.put("total_vehicles", number(counts.get("total_vehicles")));
        summary.put("active_vehicles", number(counts.get("active_vehicles")));
        summary.put("maintenance_vehicles", number(counts.get("maintenance_vehicles")));
        summary.put("open_issues", number(counts.get("open_issues")));
        summary.put("open_work_orders", number(counts.get("open_work_orders")));
        summary.put("due_reminders", number(counts.get("due_reminders")));
        summary.put("due_renewals", number(counts.get("due_renewals")));
        summary.put("low_stock_parts", number(counts.get("low_stock_parts")));
        summary.put("month_fuel_spend", counts.get("month_fuel_spend"));
        summary.put("month_expense_spend", counts.get("month_expense_spend"));

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("summary", summary);
        data.put("charts", charts(org));
        data.put("due_reminders", mapper.dueReminders(org, today.plusDays(30)));
        data.put("due_renewals", mapper.dueRenewals(org, today.plusDays(30)));
        data.put("recent_issues", mapper.recentIssues(org));
        data.put("low_stock", mapper.lowStock(org));
        data.put("onboarding", Map.of(
                "vehicles", number(counts.get("total_vehicles")),
                "issues", number(counts.get("total_issues")),
                "reminders", number(counts.get("total_reminders"))));
        return data;
    }

    public Map<String, Object> charts() {
        return charts(requireOrg());
    }

    private Map<String, Object> charts(String org) {
        Map<String, Object> charts = new LinkedHashMap<>();
        LocalDate firstMonth = LocalDate.now().minusMonths(5).withDayOfMonth(1);
        LocalDateTime start = firstMonth.atStartOfDay();
        LocalDateTime end = LocalDate.now().withDayOfMonth(1).plusMonths(1).atStartOfDay();
        Map<String, Long> openedByMonth = new HashMap<>();
        for (Map<String, Object> row : mapper.openIssuesByMonth(org, start, end)) {
            openedByMonth.put(String.valueOf(row.get("month")), number(row.get("total")).longValue());
        }
        List<String> categories = new ArrayList<>();
        List<Long> opened = new ArrayList<>();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM");
        for (int i = 5; i >= 0; i--) {
            String month = LocalDate.now().minusMonths(i).format(fmt);
            categories.add(month);
            opened.add(openedByMonth.getOrDefault(month, 0L));
        }
        charts.put("issues_trend", Map.of("kind", "line", "categories", categories,
                "series", List.of(Map.of("name", "Opened", "data", opened, "color", 1))));
        charts.put("open_issues_by_priority", Map.of("kind", "bar",
                "series", mapper.openIssuesByPriority(org)));
        charts.put("fleet_status", mapper.fleetStatus(org));
        return charts;
    }

    private static Number number(Object value) {
        return value instanceof Number n ? n : 0L;
    }

    private String requireOrg() {
        String orgId = TenantContext.orgId();
        if (orgId == null) throw new ApiException(HttpStatus.FORBIDDEN, "x-organization header is required.");
        return orgId;
    }
}
