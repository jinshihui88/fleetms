package com.fleetms.jsonapi.mapper;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.DeleteProvider;
import org.apache.ibatis.annotations.InsertProvider;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.SelectProvider;
import org.apache.ibatis.annotations.UpdateProvider;

/** MyBatis-Plus mapper for whitelisted, parameterized JSON:API CRUD on any registered table. */
public interface DynamicRecordMapper {
    @SelectProvider(type = DynamicSqlProvider.class, method = "select")
    List<Map<String, Object>> select(@Param("sql") String sql, @Param("params") Map<String, Object> params);

    @SelectProvider(type = DynamicSqlProvider.class, method = "select")
    Map<String, Object> selectOne(@Param("sql") String sql, @Param("params") Map<String, Object> params);

    @SelectProvider(type = DynamicSqlProvider.class, method = "select")
    Long count(@Param("sql") String sql, @Param("params") Map<String, Object> params);

    @InsertProvider(type = DynamicSqlProvider.class, method = "insert")
    int insert(@Param("table") String table, @Param("columns") List<String> columns,
               @Param("values") Map<String, Object> values);

    @UpdateProvider(type = DynamicSqlProvider.class, method = "update")
    int update(@Param("table") String table, @Param("values") Map<String, Object> values,
               @Param("where") String where, @Param("params") Map<String, Object> params);

    @DeleteProvider(type = DynamicSqlProvider.class, method = "delete")
    int delete(@Param("table") String table, @Param("where") String where,
               @Param("params") Map<String, Object> params);
}
