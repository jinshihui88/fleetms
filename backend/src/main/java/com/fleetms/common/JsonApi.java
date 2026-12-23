package com.fleetms.common;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Builds JSON:API 1.0 documents matching the AshJsonApi wire format. */
public final class JsonApi {
    private JsonApi() {}

    public static Map<String, Object> resource(String type, String id, Map<String, Object> attributes,
                                               Map<String, Object> relationships) {
        Map<String, Object> node = new LinkedHashMap<>();
        node.put("type", type);
        node.put("id", id);
        node.put("attributes", attributes == null ? Map.of() : attributes);
        if (relationships != null && !relationships.isEmpty()) {
            node.put("relationships", relationships);
        }
        return node;
    }

    public static Map<String, Object> single(String type, String id, Map<String, Object> attributes,
                                             Map<String, Object> relationships) {
        return Map.of("data", resource(type, id, attributes, relationships));
    }

    public static Map<String, Object> collection(List<Map<String, Object>> data, Map<String, Object> meta,
                                                 Map<String, Object> links) {
        Map<String, Object> doc = new LinkedHashMap<>();
        doc.put("data", data);
        if (meta != null) doc.put("meta", meta);
        if (links != null) doc.put("links", links);
        return doc;
    }

    public static Map<String, Object> relationship(String type, String id) {
        Map<String, Object> data = id == null ? null : Map.of("type", type, "id", id);
        Map<String, Object> rel = new LinkedHashMap<>();
        rel.put("data", data);
        return rel;
    }

    public static Map<String, Object> error(int status, String code, String detail) {
        Map<String, Object> item = new LinkedHashMap<>();
        item.put("status", String.valueOf(status));
        item.put("code", code);
        item.put("detail", detail == null ? "" : detail);
        List<Map<String, Object>> errors = new ArrayList<>();
        errors.add(item);
        return Map.of("errors", errors);
    }
}
