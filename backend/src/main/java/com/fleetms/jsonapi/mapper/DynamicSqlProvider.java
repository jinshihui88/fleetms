package com.fleetms.jsonapi.mapper;

import java.util.List;
import java.util.Map;

/**
 * SQL providers for the generic JSON:API mapper. Table and column identifiers
 * are validated against INFORMATION_SCHEMA before reaching this class; all
 * values are bound through MyBatis `#{}` parameters, never concatenated.
 */
public class DynamicSqlProvider {
    public static String select(Map<String, Object> args) {
        return String.valueOf(args.get("sql"));
    }

    @SuppressWarnings("unchecked")
    public static String insert(Map<String, Object> args) {
        String table = String.valueOf(args.get("table"));
        List<String> columns = (List<String>) args.get("columns");
        StringBuilder cols = new StringBuilder();
        StringBuilder vals = new StringBuilder();
        for (int i = 0; i < columns.size(); i++) {
            if (i > 0) {
                cols.append(", ");
                vals.append(", ");
            }
            String column = columns.get(i);
            cols.append('`').append(column).append('`');
            vals.append("#{values.").append(column).append('}');
        }
        return "INSERT INTO `" + table + "` (" + cols + ") VALUES (" + vals + ")";
    }

    @SuppressWarnings("unchecked")
    public static String update(Map<String, Object> args) {
        String table = String.valueOf(args.get("table"));
        Map<String, Object> values = (Map<String, Object>) args.get("values");
        String where = String.valueOf(args.get("where"));
        StringBuilder set = new StringBuilder();
        int i = 0;
        for (String column : values.keySet()) {
            if (i++ > 0) set.append(", ");
            set.append('`').append(column).append("` = #{values.").append(column).append('}');
        }
        return "UPDATE `" + table + "` SET " + set + " WHERE " + where;
    }

    public static String delete(Map<String, Object> args) {
        String table = String.valueOf(args.get("table"));
        String where = String.valueOf(args.get("where"));
        return "DELETE FROM `" + table + "` WHERE " + where;
    }
}
