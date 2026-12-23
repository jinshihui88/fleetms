package com.fleetms.storage;

import com.fleetms.common.ApiResponse;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/uploads")
public class UploadController {
    private final StorageService storage;

    public UploadController(StorageService storage) { this.storage = storage; }

    @PostMapping
    public ApiResponse<Map<String, Object>> create(@RequestParam("file") MultipartFile file) {
        return ApiResponse.ok(storage.store(file), "Upload stored.");
    }

    @DeleteMapping
    public ApiResponse<Void> delete(@RequestParam("key") String key) {
        storage.delete(key);
        return new ApiResponse<>(true, null, "Upload deleted.", java.time.Instant.now());
    }

    @PostMapping("/delete")
    public ApiResponse<Void> deleteLegacy(@RequestParam("key") String key) {
        storage.delete(key);
        return new ApiResponse<>(true, null, "Upload deleted.", java.time.Instant.now());
    }
}
