package com.fleetms.rag.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@TableName("qa_messages")
@Data
public class QaMessage {
    @TableId(type = IdType.ASSIGN_UUID)
    private String id;
    private String sessionId;
    private String role;
    private String content;
    private String citations;
    private LocalDateTime insertedAt;
    private String organizationId;
}
