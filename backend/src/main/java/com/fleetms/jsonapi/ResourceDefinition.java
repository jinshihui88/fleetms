package com.fleetms.jsonapi;

import java.util.List;
import java.util.Map;

/** Metadata describing one AshJsonApi-compatible resource type and its MySQL table. */
public record ResourceDefinition(
        String type,
        String path,
        String table,
        boolean orgScoped,
        boolean softDelete,
        String defaultSort,
        List<String> search,
        Map<String, String> relationships) {

    public ResourceDefinition {
        search = search == null ? List.of() : search;
        relationships = relationships == null ? Map.of() : relationships;
    }
}
