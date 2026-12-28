package com.fleetms.rag.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@TableName("document_chunks")
@Data
public class DocumentChunk {
    @TableId(type = IdType.ASSIGN_UUID)
    private String id;
    private String documentId;
    private String knowledgeBaseId;
    private Integer chunkIndex;
    private String content;
    private LocalDateTime insertedAt;
    private String organizationId;
}
