package com.fleetms.jsonapi;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fleetms.common.ApiException;
import com.fleetms.jsonapi.mapper.SchemaMapper;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.core.io.ClassPathResource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/** Loads resource definitions and discovers real columns from INFORMATION_SCHEMA. */
@Component
public class ResourceRegistry {
    private final Map<String, ResourceDefinition> byType = new LinkedHashMap<>();
    private final Map<String, ResourceDefinition> byPath = new LinkedHashMap<>();
    private final Map<String, Set<String>> columnsByTable = new ConcurrentHashMap<>();
    private final SchemaMapper schemaMapper;

    public ResourceRegistry(SchemaMapper schemaMapper, ObjectMapper objectMapper) {
        this.schemaMapper = schemaMapper;
        try (InputStream in = new ClassPathResource("resources.json").getInputStream()) {
            Map<String, List<ResourceDefinition>> parsed = objectMapper.readValue(in,
                    new TypeReference<>() {});
            for (ResourceDefinition def : parsed.get("resources")) {
                byType.put(def.type(), def);
                byPath.put(def.path(), def);
            }
        } catch (IOException ex) {
            throw new IllegalStateException("Cannot load resources.json", ex);
        }
    }

    public ResourceDefinition get(String type) {
        ResourceDefinition def = byType.get(type);
        if (def == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "未知资源类型：" + type);
        }
        return def;
    }

    public boolean contains(String type) { return byType.containsKey(type); }

    /** Resolves a plural JSON:API URL segment (e.g. `work-orders`) to its canonical type. */
    public String resolveType(String pathOrType) {
        ResourceDefinition def = byPath.get(pathOrType);
        return def == null ? pathOrType : def.type();
    }

    public Set<String> columns(ResourceDefinition def) {
        return columns(def.table());
    }

    public Set<String> columns(String table) {
        return columnsByTable.computeIfAbsent(table, t -> {
            Set<String> cols = new HashSet<>();
            for (String column : schemaMapper.columns(t)) {
                if (column != null) cols.add(column.toLowerCase());
            }
            return cols;
        });
    }

    public boolean tableHasColumn(String table, String column) {
        return schemaMapper.hasColumn(table, column) > 0;
    }

    public Map<String, ResourceDefinition> all() { return byType; }
}
