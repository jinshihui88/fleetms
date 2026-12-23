package com.fleetms.reports;

import com.fleetms.accounts.mapper.OrganizationMapper;
import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
public class ReportController {
    private final ReportService reports;
    private final OrganizationMapper organizations;

    public ReportController(ReportService reports, OrganizationMapper organizations) {
        this.reports = reports;
        this.organizations = organizations;
    }

    @GetMapping("/api/v1/reports/{kind}")
    public Map<String, Object> json(@PathVariable String kind) {
        List<Map<String, Object>> rows = reports.rows(kind);
        return Map.of("data", rows, "meta", Map.of("total", rows.size()));
    }

    @GetMapping("/o/{orgId}/reports/{kind}.csv")
    public ResponseEntity<byte[]> csv(@PathVariable String orgId, @PathVariable String kind) {
        resolveTenant(orgId);
        return csvResponse(kind + ".csv", reports.csv(kind));
    }

    @GetMapping("/o/{orgId}/vehicles/import-template.csv")
    public ResponseEntity<byte[]> importTemplate(@PathVariable String orgId) {
        resolveTenant(orgId);
        return csvResponse("vehicles-import-template.csv", reports.vehicleImportTemplate());
    }

    @PostMapping("/api/v1/vehicles/import")
    public Map<String, Object> importVehicles(@RequestParam("file") MultipartFile file) {
        return reports.importVehicles(file);
    }

    private ResponseEntity<byte[]> csvResponse(String filename, String content) {
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.attachment().filename(filename).build().toString())
                .contentType(new MediaType("text", "csv", StandardCharsets.UTF_8))
                .body(content.getBytes(StandardCharsets.UTF_8));
    }

    private void resolveTenant(String orgId) {
        if (TenantContext.orgId() != null) return;
        var org = organizations.findByPublicIdOrId(orgId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Organization not found."));
        TenantContext.setOrg(org.getId(), org.getPublicId());
    }
}
