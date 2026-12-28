package com.fleetms.rag.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@TableName("documents")
@Data
public class Document {
    @TableId(type = IdType.ASSIGN_UUID)
    private String id;
    private String knowledgeBaseId;
    private String fileName;
    private String fileKey;
    private String mimeType;
    private Long fileSize;
    private String status;
    private String errorMessage;
    private Integer chunkCount;
    private LocalDateTime insertedAt;
    private LocalDateTime updatedAt;
    private LocalDateTime archivedAt;
    private String uploadedBy;
    private String organizationId;
}
