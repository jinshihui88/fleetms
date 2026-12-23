package com.fleetms.storage;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

/** Local disk storage implementing the same upload contract as ApiUploadController. */
@Service
public class StorageService {
    private final Path root;

    public StorageService(@Value("${fleetms.storage.dir:./storage}") String dir) {
        this.root = Path.of(dir).toAbsolutePath().normalize();
    }

    public Map<String, Object> store(MultipartFile file) {
        if (file.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "Empty upload.");
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "Organization context is required.");
        String safeName = Path.of(file.getOriginalFilename() == null ? "file" : file.getOriginalFilename())
                .getFileName().toString().replaceAll("[^a-zA-Z0-9._-]", "_");
        String key = org + "/" + UUID.randomUUID() + "_" + safeName;
        try {
            Path target = root.resolve(key).normalize();
            if (!target.startsWith(root)) throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid file path.");
            Files.createDirectories(target.getParent());
            file.transferTo(target);
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Failed to store upload.");
        }
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("key", key);
        result.put("url", "/api/v1/uploads/" + key);
        result.put("filename", safeName);
        result.put("content_type", file.getContentType());
        result.put("byte_size", file.getSize());
        return result;
    }

    public void delete(String key) {
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "Organization context is required.");
        if (!key.startsWith(org + "/")) throw new ApiException(HttpStatus.FORBIDDEN, "Invalid storage key.");
        try {
            Files.deleteIfExists(root.resolve(key).normalize());
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Failed to delete upload.");
        }
    }
}
