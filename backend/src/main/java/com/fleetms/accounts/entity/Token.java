package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("tokens")
public class Token {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("jti")
    private String jti;
    @TableField("subject")
    private String subject;
    @TableField("purpose")
    private String purpose;
    @TableField("expires_at")
    private LocalDateTime expiresAt;
    @TableField("extra_data")
    private String extraData;
    @TableField("created_at")
    private LocalDateTime createdAt;
}
