package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("invitations")
public class Invitation {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("email")
    private String email;
    @TableField("role_id")
    private String roleId;
    @TableField("status")
    private String status;
    @TableField("hashed_token")
    private String hashedToken;
    @TableField("expires_at")
    private LocalDateTime expiresAt;
    @TableField("organization_id")
    private String organizationId;
    @TableField("inserted_at")
    private LocalDateTime insertedAt;
    @TableField("updated_at")
    private LocalDateTime updatedAt;
}
