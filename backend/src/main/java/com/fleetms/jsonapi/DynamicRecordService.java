package com.fleetms.jsonapi;

import com.fleetms.common.ApiException;
import com.fleetms.common.JsonApi;
import com.fleetms.common.TenantContext;
import com.fleetms.jsonapi.mapper.DynamicRecordMapper;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

/**
 * Generic, tenant-scoped JSON:API CRUD engine backed by MyBatis-Plus mappers.
 * Every table/column identifier is validated against INFORMATION_SCHEMA and every
 * value is bound through MyBatis parameters, never concatenated into SQL.
 */
@Service
public class DynamicRecordService {
    private final DynamicRecordMapper mapper;
    private final ResourceRegistry registry;
    private final List<ResourceHook> hooks;

    public DynamicRecordService(DynamicRecordMapper mapper, ResourceRegistry registry, List<ResourceHook> hooks) {
        this.mapper = mapper;
        this.registry = registry;
        this.hooks = hooks;
    }

    public Map<String, Object> list(String type, Map<String, String> query) {
        ResourceDefinition def = registry.get(type);
        Set<String> columns = registry.columns(def);
        Where where = new Where();
        if (def.orgScoped()) where.eq("organization_id", requireOrg());
        if (def.softDelete() && columns.contains("archived_at")) where.raw("archived_at IS NULL");

        for (var entry : query.entrySet()) {
            String key = entry.getKey();
            String value = entry.getValue();
            if (value == null || value.isBlank()) continue;
            if (key.startsWith("filter[") && key.endsWith("]")) {
                String column = key.substring(7, key.length() - 1).toLowerCase();
                if (!columns.contains(column)) {
                    throw new ApiException(HttpStatus.BAD_REQUEST, "Unknown filter field: " + column);
                }
                if (value.contains(",")) {
                    where.in(column, List.of(value.split(",")));
                } else if (value.startsWith("*") || value.endsWith("*")) {
                    where.like(column, value.replace("*", "%"));
                } else {
                    where.eq(column, value);
                }
            } else if ("q".equals(key) && !def.search().isEmpty()) {
                List<String> searchable = def.search().stream().filter(columns::contains).toList();
                where.orLike(searchable, "%" + value + "%");
            }
        }

        int page = parseInt(query.getOrDefault("page[number]", "1"), 1);
        int size = Math.min(parseInt(query.getOrDefault("page[size]",
                query.getOrDefault("page[limit]", "25")), 25), 100);
        int offset = query.containsKey("page[offset]")
                ? parseInt(query.get("page[offset]"), 0) : (page - 1) * size;

        String sort = query.getOrDefault("sort", def.defaultSort());
        String orderBy = "inserted_at DESC";
        if (sort != null && !sort.isBlank()) {
            boolean desc = sort.startsWith("-");
            String column = (desc ? sort.substring(1) : sort).toLowerCase();
            if (columns.contains(column)) {
                orderBy = "`" + column + "`" + (desc ? " DESC" : " ASC");
            }
        }

        Long total = mapper.count("SELECT COUNT(*) FROM `" + def.table() + "` WHERE " + where.sql, where.params);
        where.params.put("limit", size);
        where.params.put("offset", offset);
        List<Map<String, Object>> rows = mapper.select(
                "SELECT * FROM `" + def.table() + "` WHERE " + where.sql
                        + " ORDER BY " + orderBy + " LIMIT #{params.limit} OFFSET #{params.offset}",
                where.params);

        Map<String, Object> includeIndex = new LinkedHashMap<>();
        String include = query.get("include");
        if (include != null && !include.isBlank()) {
            for (String rel : include.split(",")) {
                String fk = fkColumnFor(def, rel.trim());
                String target = fk == null ? null : def.relationships().get(fk);
                if (target == null) continue;
                for (Map<String, Object> row : rows) {
                    Object refId = row.get(fk);
                    if (refId != null && !includeIndex.containsKey(String.valueOf(refId))) {
                        try {
                            Map<String, Object> related = get(target, String.valueOf(refId));
                            includeIndex.put(String.valueOf(refId), related.get("data"));
                        } catch (ApiException ignored) {
                            // A dangling reference is omitted from `included`.
                        }
                    }
                }
            }
        }

        List<Map<String, Object>> data = rows.stream().map(row -> toResource(def, row)).toList();
        long totalCount = total == null ? 0 : total;
        int totalPages = (int) Math.ceil((double) totalCount / size);
        Map<String, Object> meta = new LinkedHashMap<>();
        meta.put("total", totalCount);
        meta.put("page", page);
        meta.put("size", size);
        meta.put("pages", totalPages);
        Map<String, Object> doc = JsonApi.collection(data, meta, null);
        if (!includeIndex.isEmpty()) doc.put("included", new ArrayList<>(includeIndex.values()));
        return doc;
    }

    public Map<String, Object> get(String type, String id) {
        ResourceDefinition def = registry.get(type);
        Set<String> columns = registry.columns(def);
        Where where = new Where();
        where.eq("id", id);
        if (def.orgScoped()) where.eq("organization_id", requireOrg());
        if (def.softDelete() && columns.contains("archived_at")) where.raw("archived_at IS NULL");
        Map<String, Object> row = mapper.selectOne(
                "SELECT * FROM `" + def.table() + "` WHERE " + where.sql + " LIMIT 1", where.params);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Resource not found: " + type + "/" + id);
        }
        return JsonApi.single(def.type(), id, attributes(def, row), relationships(def, row));
    }

    public Map<String, Object> create(String type, Map<String, Object> attributes,
                                      Map<String, Object> relationships) {
        ResourceDefinition def = registry.get(type);
        Set<String> columns = registry.columns(def);
        Map<String, Object> values = new LinkedHashMap<>();
        if (attributes != null) values.putAll(attributes);
        if (relationships != null) {
            relationships.forEach((name, value) -> {
                String fk = fkColumnFor(def, name);
                if (fk != null && value instanceof Map<?, ?> rel && rel.get("data") instanceof Map<?, ?> ref) {
                    values.put(fk, ref.get("id"));
                }
            });
        }
        validateColumns(values, columns);
        hooksFor(type).forEach(hook -> hook.beforeCreate(values));

        String id = UUID.randomUUID().toString();
        values.put("id", id);
        if (def.orgScoped()) values.put("organization_id", requireOrg());
        LocalDateTime now = LocalDateTime.now(ZoneOffset.UTC);
        if (columns.contains("inserted_at") && !values.containsKey("inserted_at")) values.put("inserted_at", now);
        if (columns.contains("updated_at") && !values.containsKey("updated_at")) values.put("updated_at", now);

        mapper.insert(def.table(), new ArrayList<>(values.keySet()), values);
        hooksFor(type).forEach(hook -> hook.afterCreate(id, values));
        return get(type, id);
    }

    public Map<String, Object> update(String type, String id, Map<String, Object> attributes,
                                      Map<String, Object> relationships) {
        ResourceDefinition def = registry.get(type);
        Set<String> columns = registry.columns(def);
        Map<String, Object> values = new LinkedHashMap<>();
        if (attributes != null) values.putAll(attributes);
        if (relationships != null) {
            relationships.forEach((name, value) -> {
                String fk = fkColumnFor(def, name);
                if (fk != null && value instanceof Map<?, ?> rel && rel.get("data") instanceof Map<?, ?> ref) {
                    values.put(fk, ref.get("id"));
                }
            });
        }
        validateColumns(values, columns);
        values.remove("id");
        values.remove("organization_id");
        if (columns.contains("updated_at")) values.put("updated_at", LocalDateTime.now(ZoneOffset.UTC));
        hooksFor(type).forEach(hook -> hook.beforeUpdate(id, values));

        if (!values.isEmpty()) {
            Where where = new Where();
            where.eq("id", id);
            if (def.orgScoped()) where.eq("organization_id", requireOrg());
            int updated = mapper.update(def.table(), values, where.text(), where.params);
            if (updated == 0) {
                throw new ApiException(HttpStatus.NOT_FOUND, "Resource not found: " + type + "/" + id);
            }
        }
        hooksFor(type).forEach(hook -> hook.afterUpdate(id, values));
        return get(type, id);
    }

    public void delete(String type, String id) {
        ResourceDefinition def = registry.get(type);
        Set<String> columns = registry.columns(def);
        hooksFor(type).forEach(hook -> hook.beforeDelete(id));
        Where where = new Where();
        where.eq("id", id);
        if (def.orgScoped()) where.eq("organization_id", requireOrg());
        int changed;
        if (def.softDelete() && columns.contains("archived_at")) {
            Map<String, Object> values = new LinkedHashMap<>();
            values.put("archived_at", LocalDateTime.now(ZoneOffset.UTC));
            changed = mapper.update(def.table(), values, where.text(), where.params);
        } else {
            changed = mapper.delete(def.table(), where.text(), where.params);
        }
        if (changed == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Resource not found: " + type + "/" + id);
        }
    }

    /** Clears `archived_at` for a soft-deleted record (restore endpoint). */
    public Map<String, Object> restore(String type, String id) {
        ResourceDefinition def = registry.get(type);
        if (!def.softDelete() || !registry.columns(def).contains("archived_at")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Resource does not support restore.");
        }
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("archived_at", null);
        Where where = new Where();
        where.eq("id", id);
        where.eq("organization_id", requireOrg());
        int changed = mapper.update(def.table(), values, where.text(), where.params);
        if (changed == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Resource not found: " + type + "/" + id);
        }
        return get(type, id);
    }

    private List<ResourceHook> hooksFor(String type) {
        return hooks.stream().filter(h -> h.resourceType().equals(type)).toList();
    }

    private String fkColumnFor(ResourceDefinition def, String relationshipName) {
        String candidate = relationshipName.endsWith("_id") ? relationshipName : relationshipName + "_id";
        return registry.columns(def).contains(candidate) ? candidate : null;
    }

    private void validateColumns(Map<String, Object> values, Set<String> columns) {
        for (String key : values.keySet()) {
            if (!columns.contains(key) && !key.equals("id")) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Unknown attribute: " + key);
            }
        }
    }

    private String requireOrg() {
        String orgId = TenantContext.orgId();
        if (orgId == null) {
            throw new ApiException(HttpStatus.FORBIDDEN, "The x-organization header is required.");
        }
        return orgId;
    }

    private Map<String, Object> toResource(ResourceDefinition def, Map<String, Object> row) {
        String id = String.valueOf(row.get("id"));
        return JsonApi.resource(def.type(), id, attributes(def, row), relationships(def, row));
    }

    private Map<String, Object> attributes(ResourceDefinition def, Map<String, Object> row) {
        Map<String, Object> attrs = new LinkedHashMap<>();
        Set<String> relFks = new java.util.HashSet<>();
        def.relationships().keySet().forEach(k -> relFks.add(k.endsWith("_id") ? k : k + "_id"));
        row.forEach((k, v) -> {
            if (!k.equals("id") && !k.equals("organization_id") && !relFks.contains(k)) {
                attrs.put(k, normalize(v));
            }
        });
        return attrs;
    }

    private Map<String, Object> relationships(ResourceDefinition def, Map<String, Object> row) {
        Map<String, Object> rels = new LinkedHashMap<>();
        def.relationships().forEach((fk, targetType) -> {
            String name = fk.endsWith("_id") ? fk.substring(0, fk.length() - 3) : fk;
            if (row.containsKey(fk)) {
                rels.put(name, JsonApi.relationship(targetType,
                        row.get(fk) == null ? null : String.valueOf(row.get(fk))));
            }
        });
        return rels;
    }

    public static Object normalize(Object value) {
        if (value == null) return null;
        if (value instanceof Timestamp ts) return ts.toInstant().toString();
        if (value instanceof java.sql.Date date) return date.toString();
        if (value instanceof java.sql.Time time) return time.toString();
        if (value instanceof BigDecimal bd) return bd.doubleValue();
        if (value instanceof byte[] bytes) return Base64.getEncoder().encodeToString(bytes);
        if (value instanceof LocalDateTime dt) return dt.toInstant(ZoneOffset.UTC).toString();
        return value;
    }

    private static int parseInt(String value, int fallback) {
        try { return Integer.parseInt(value); } catch (NumberFormatException ex) { return fallback; }
    }

    /** Builds a parameterized WHERE clause; each value is bound as #{params.pN}. */
    private static final class Where {
        final StringBuilder sql = new StringBuilder("1=1");
        final Map<String, Object> params = new LinkedHashMap<>();
        private int index = 0;

        private String bind(Object value) {
            String key = "p" + index++;
            params.put(key, value);
            return "#{params." + key + "}";
        }

        String text() { return sql.toString(); }

        void raw(String fragment) {
            sql.append(" AND ").append(fragment);
        }

        void eq(String column, Object value) {
            sql.append(" AND `").append(column).append("` = ").append(bind(value));
        }

        void in(String column, List<String> values) {
            sql.append(" AND `").append(column).append("` IN (");
            for (int i = 0; i < values.size(); i++) {
                if (i > 0) sql.append(", ");
                sql.append(bind(values.get(i).trim()));
            }
            sql.append(")");
        }

        void like(String column, String pattern) {
            sql.append(" AND `").append(column).append("` LIKE ").append(bind(pattern));
        }

        void orLike(List<String> columns, String pattern) {
            if (columns.isEmpty()) return;
            sql.append(" AND (");
            for (int i = 0; i < columns.size(); i++) {
                if (i > 0) sql.append(" OR ");
                sql.append('`').append(columns.get(i)).append("` LIKE ").append(bind(pattern));
            }
            sql.append(")");
        }
    }
}
