package com.fleetms.reports;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import com.fleetms.reports.mapper.ReportMapper;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.StringWriter;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

/** CSV exports and bulk vehicle import matching the original report routes. */
@Service
public class ReportService {
    private final ReportMapper mapper;

    public ReportService(ReportMapper mapper) { this.mapper = mapper; }

    public List<Map<String, Object>> rows(String kind) {
        String org = requireOrg();
        return switch (kind) {
            case "maintenance" -> mapper.maintenance(org);
            case "cost-of-ownership" -> mapper.costOfOwnership(org);
            case "fuel" -> mapper.fuel(org);
            case "roster" -> mapper.roster(org);
            default -> throw new ApiException(HttpStatus.NOT_FOUND, "未知报表：" + kind);
        };
    }

    private static final Map<String, String> CSV_HEADERS = Map.ofEntries(
            Map.entry("work_order_number", "工单编号"), Map.entry("status", "状态"),
            Map.entry("repair_category", "维修类别"), Map.entry("mileage", "里程"),
            Map.entry("issued_at", "派单时间"), Map.entry("completed_at", "完工时间"),
            Map.entry("vehicle_name", "车辆名称"), Map.entry("license_plate", "车牌号"),
            Map.entry("id", "编号"), Map.entry("name", "名称"), Map.entry("purchase_price", "购置价格"),
            Map.entry("fuel_cost", "燃油费用"), Map.entry("expense_cost", "其他费用"),
            Map.entry("refueled_at", "加油时间"), Map.entry("odometer", "里程表读数"),
            Map.entry("quantity", "数量"), Map.entry("cost", "费用"), Map.entry("fuel_type", "燃油类型"),
            Map.entry("location", "地点"), Map.entry("first_name", "姓"), Map.entry("last_name", "名"),
            Map.entry("start_datetime", "开始时间"), Map.entry("end_datetime", "结束时间")
    );

    public String csv(String kind) {
        List<Map<String, Object>> rows = rows(kind);
        List<String> headers = rows.isEmpty() ? List.of("无数据") : new ArrayList<>(rows.get(0).keySet());
        StringWriter out = new StringWriter();
        writeRow(out, headers.stream().map(h -> CSV_HEADERS.getOrDefault(h, h)).toList());
        for (Map<String, Object> row : rows) {
            List<String> values = headers.stream().map(h -> stringValue(row.get(h))).toList();
            writeRow(out, values);
        }
        return out.toString();
    }

    public String vehicleImportTemplate() {
        return "name,license_plate,vin,chassis_number,model_code,category,type,status,year,mileage,notes\n"
                + "货车01,ABC-1234,,\"\",,货车,重型,在用,2022,45000,\n";
    }

    /** Bulk-imports vehicles from the same CSV template used by VehicleLive.Import. */
    public Map<String, Object> importVehicles(MultipartFile file) {
        String org = requireOrg();
        int created = 0;
        List<String> errors = new ArrayList<>();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(file.getInputStream(), StandardCharsets.UTF_8))) {
            String headerLine = reader.readLine();
            if (headerLine == null) throw new ApiException(HttpStatus.BAD_REQUEST, "CSV 文件为空。");
            List<String> headers = parseCsvLine(headerLine);
            String line;
            int rowNo = 1;
            while ((line = reader.readLine()) != null) {
                rowNo++;
                if (line.isBlank()) continue;
                List<String> values = parseCsvLine(line);
                Map<String, String> record = new LinkedHashMap<>();
                for (int i = 0; i < Math.min(headers.size(), values.size()); i++) {
                    record.put(headers.get(i).trim().toLowerCase(), values.get(i).trim());
                }
                if (!record.containsKey("name") || record.get("name").isBlank()) {
                    errors.add("第 " + rowNo + " 行：车辆名称不能为空");
                    continue;
                }
                mapper.insertVehicle(UUID.randomUUID().toString(), org, record.get("name"),
                        record.get("license_plate"), record.get("vin"), record.get("chassis_number"),
                        record.get("model_code"), record.get("category"), record.get("type"),
                        record.getOrDefault("status", "在用"), parseLong(record.get("year")),
                        parseDecimal(record.get("mileage")), record.get("notes"),
                        LocalDateTime.now(ZoneOffset.UTC));
                created++;
            }
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "无法读取 CSV 文件。");
        }
        return Map.of("created", created, "errors", errors);
    }

    private static void writeRow(StringWriter out, List<String> values) {
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) out.append(',');
            String v = values.get(i) == null ? "" : values.get(i);
            out.append('"').append(v.replace("\"", "\"\"")).append('"');
        }
        out.append('\n');
    }

    private static String stringValue(Object value) {
        if (value == null) return "";
        if (value instanceof Timestamp ts) return ts.toInstant().toString();
        return String.valueOf(value);
    }

    private static List<String> parseCsvLine(String line) {
        List<String> result = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean quoted = false;
        for (int i = 0; i < line.length(); i++) {
            char c = line.charAt(i);
            if (c == '"') {
                if (quoted && i + 1 < line.length() && line.charAt(i + 1) == '"') {
                    current.append('"');
                    i++;
                } else quoted = !quoted;
            } else if (c == ',' && !quoted) {
                result.add(current.toString());
                current.setLength(0);
            } else current.append(c);
        }
        result.add(current.toString());
        return result;
    }

    private static Long parseLong(String value) {
        try { return value == null || value.isBlank() ? null : Long.valueOf(value); }
        catch (NumberFormatException ex) { return null; }
    }

    private static BigDecimal parseDecimal(String value) {
        try { return value == null || value.isBlank() ? null : new BigDecimal(value); }
        catch (NumberFormatException ex) { return null; }
    }

    private String requireOrg() {
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "缺少组织上下文。");
        return org;
    }
}
