package com.fleetms.jsonapi.mapper;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

/** Small targeted statements used by JSON:API custom actions. */
public interface ActionMapper {
    @Update("UPDATE `${table}` SET archived_at = NULL WHERE id = #{id} AND organization_id = #{orgId}")
    int restore(@Param("table") String table, @Param("id") String id, @Param("orgId") String orgId);

    @Update("UPDATE part_stocks SET quantity = GREATEST(0, COALESCE(quantity, 0) + #{delta}) "
            + "WHERE id = #{id} AND organization_id = #{orgId}")
    int adjustStock(@Param("id") String id, @Param("orgId") String orgId, @Param("delta") BigDecimal delta);

    @Select("SELECT permission_id FROM role_permissions WHERE role_id = #{roleId} AND organization_id = #{orgId}")
    List<Map<String, Object>> rolePermissions(@Param("roleId") String roleId, @Param("orgId") String orgId);
}
