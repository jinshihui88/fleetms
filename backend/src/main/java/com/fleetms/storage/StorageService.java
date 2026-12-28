package com.fleetms.storage;

import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

/** 本地磁盘文件存储。 */
@Service
public class StorageService {
    private final Path root;

    public StorageService(@Value("${fleetms.storage.dir:./storage}") String dir) {
        this.root = Path.of(dir).toAbsolutePath().normalize();
    }

    public Map<String, Object> store(MultipartFile file) {
        if (file.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "上传文件为空。");
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "缺少组织上下文。");
        String safeName = Path.of(file.getOriginalFilename() == null ? "file" : file.getOriginalFilename())
                .getFileName().toString().replaceAll("[^a-zA-Z0-9._-]", "_");
        String key = org + "/" + UUID.randomUUID() + "_" + safeName;
        try {
            Path target = root.resolve(key).normalize();
            if (!target.startsWith(root)) throw new ApiException(HttpStatus.BAD_REQUEST, "文件路径无效。");
            Files.createDirectories(target.getParent());
            file.transferTo(target);
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "保存上传文件失败。");
        }
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("key", key);
        result.put("url", "/api/v1/uploads/" + key);
        result.put("filename", safeName);
        result.put("content_type", file.getContentType());
        result.put("byte_size", file.getSize());
        return result;
    }

    /** 按组织与存储键读取文件，供异步索引任务使用。 */
    public InputStream open(String orgId, String key) {
        if (orgId == null || key == null || !key.startsWith(orgId + "/")) {
            throw new ApiException(HttpStatus.FORBIDDEN, "存储键无效。");
        }
        try {
            Path target = root.resolve(key).normalize();
            if (!target.startsWith(root) || !Files.isRegularFile(target)) {
                throw new ApiException(HttpStatus.NOT_FOUND, "文件不存在。");
            }
            return Files.newInputStream(target);
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "读取文件失败。");
        }
    }

    public void delete(String key) {
        String org = TenantContext.orgId();
        if (org == null) throw new ApiException(HttpStatus.FORBIDDEN, "缺少组织上下文。");
        if (!key.startsWith(org + "/")) throw new ApiException(HttpStatus.FORBIDDEN, "存储键无效。");
        try {
            Files.deleteIfExists(root.resolve(key).normalize());
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "删除上传文件失败。");
        }
    }
}
