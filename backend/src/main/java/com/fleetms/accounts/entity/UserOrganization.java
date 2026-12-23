package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("user_organizations")
public class UserOrganization {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("organization_id")
    private String organizationId;
    @TableField("user_id")
    private String userId;
    @TableField("status")
    private String status;
    @TableField("inserted_at")
    private LocalDateTime insertedAt;
    @TableField("updated_at")
    private LocalDateTime updatedAt;
}
