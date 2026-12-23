package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("api_keys")
public class ApiKey {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("api_key_hash")
    private byte[] apiKeyHash;
    @TableField("expires_at")
    private LocalDateTime expiresAt;
    @TableField("user_id")
    private String userId;
    @TableField("organization_id")
    private String organizationId;
    @TableField("inserted_at")
    private LocalDateTime insertedAt;
}
