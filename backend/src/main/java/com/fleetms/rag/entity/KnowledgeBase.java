package com.fleetms.rag.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@TableName("knowledge_bases")
@Data
public class KnowledgeBase {
    @TableId(type = IdType.ASSIGN_UUID)
    private String id;
    private String name;
    private String description;
    private String embeddingModel;
    private Integer embeddingDimension;
    private Integer chunkSize;
    private Integer chunkOverlap;
    private String status;
    private LocalDateTime insertedAt;
    private LocalDateTime updatedAt;
    private LocalDateTime archivedAt;
    private String createdBy;
    private String organizationId;
}
