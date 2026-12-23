package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("organizations")
public class Organization {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("name")
    private String name;
    @TableField("public_id")
    private String publicId;
    @TableField("unit_system")
    private String unitSystem;
    @TableField("currency")
    private String currency;
    @TableField("timezone")
    private String timezone;
    @TableField("date_format")
    private String dateFormat;
    @TableField("account_type")
    private String accountType;
    @TableField("status")
    private String status;
    @TableField("suspended_at")
    private LocalDateTime suspendedAt;
    @TableField("suspension_reason")
    private String suspensionReason;
    @TableField("inserted_at")
    private LocalDateTime insertedAt;
    @TableField("updated_at")
    private LocalDateTime updatedAt;
}
