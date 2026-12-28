package com.fleetms.rag.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@TableName("qa_sessions")
@Data
public class QaSession {
    @TableId(type = IdType.ASSIGN_UUID)
    private String id;
    private String knowledgeBaseId;
    private String title;
    private LocalDateTime insertedAt;
    private LocalDateTime updatedAt;
    private LocalDateTime archivedAt;
    private String userId;
    private String organizationId;
}
