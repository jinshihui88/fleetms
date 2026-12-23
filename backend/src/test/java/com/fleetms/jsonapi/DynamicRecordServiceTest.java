package com.fleetms.jsonapi;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import com.fleetms.jsonapi.mapper.DynamicRecordMapper;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class DynamicRecordServiceTest {
    private DynamicRecordMapper mapper;
    private ResourceRegistry registry;
    private DynamicRecordService service;

    @BeforeEach
    void setUp() {
        mapper = mock(DynamicRecordMapper.class);
        registry = mock(ResourceRegistry.class);
        ResourceDefinition def = new ResourceDefinition("vehicle", "vehicles", "vehicles", true, false,
                "-inserted_at", List.of("name"), Map.of("vehicle_group_id", "vehicle-group"));
        when(registry.get("vehicle")).thenReturn(def);
        when(registry.columns(def)).thenReturn(Set.of(
                "id", "organization_id", "name", "status", "inserted_at", "updated_at", "vehicle_group_id"));
        service = new DynamicRecordService(mapper, registry, List.of());
        TenantContext.setOrg("org-1", "demo-org");
    }

    @AfterEach
    void tearDown() { TenantContext.clear(); }

    @Test
    void listFiltersAreTenantScopedAndParameterized() {
        when(mapper.count(anyString(), anyMap())).thenReturn(1L);
        when(mapper.select(anyString(), anyMap())).thenReturn(List.of(
                Map.of("id", "v1", "name", "Truck 01", "status", "Active")));

        Map<String, Object> doc = service.list("vehicle",
                Map.of("filter[status]", "Active", "page[size]", "10"));
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> data = (List<Map<String, Object>>) doc.get("data");
        assertEquals(1, data.size());
        assertEquals("vehicle", data.get(0).get("type"));
        assertEquals("Truck 01", ((Map<?, ?>) data.get(0).get("attributes")).get("name"));
        verify(mapper).count(anyString(), anyMap());
        verify(mapper).select(anyString(), anyMap());
    }

    @Test
    void createRejectsUnknownAttributes() {
        assertThrows(ApiException.class,
                () -> service.create("vehicle", Map.of("malicious_column", "x"), Map.of()));
    }

    @Test
    void updateBindsWhitelistedValuesOnly() {
        when(mapper.update(eq("vehicles"), anyMap(), anyString(), anyMap())).thenReturn(1);
        when(mapper.selectOne(anyString(), anyMap())).thenReturn(Map.of("id", "v1", "status", "Maintenance"));

        Map<String, Object> updated = service.update("vehicle", "v1", Map.of("status", "Maintenance"), Map.of());
        assertTrue(String.valueOf(updated).contains("Maintenance"));
        verify(mapper).update(eq("vehicles"), anyMap(), anyString(), anyMap());
    }
}
