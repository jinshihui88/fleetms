package com.fleetms.jsonapi;

import java.util.Map;

/** 资源写入钩子。 */
public interface ResourceHook {
    String resourceType();

    default void beforeCreate(Map<String, Object> attributes) {}

    default void afterCreate(String id, Map<String, Object> attributes) {}

    default void beforeUpdate(String id, Map<String, Object> changes) {}

    default void afterUpdate(String id, Map<String, Object> changes) {}

    default void beforeDelete(String id) {}
}
