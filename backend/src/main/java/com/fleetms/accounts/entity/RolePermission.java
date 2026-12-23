package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("role_permissions")
public class RolePermission {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("role_id")
    private String roleId;
    @TableField("permission_id")
    private String permissionId;
    @TableField("organization_id")
    private String organizationId;
}
