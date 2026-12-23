package com.fleetms.jsonapi.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

/** Reads table metadata from INFORMATION_SCHEMA for the dynamic JSON:API layer. */
public interface SchemaMapper {
    @Select("SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS "
            + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = #{table}")
    List<String> columns(@Param("table") String table);

    @Select("SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS "
            + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = #{table} AND COLUMN_NAME = #{column}")
    int hasColumn(@Param("table") String table, @Param("column") String column);
}
