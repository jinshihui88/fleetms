package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("roles")
public class Role {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("name")
    private String name;
    @TableField("description")
    private String description;
    // 属性名避开 MySQL 保留字 system，否则生成的 AS system 别名会报错
    @TableField("is_system")
    private Boolean isSystem;
    @TableField("organization_id")
    private String organizationId;
}
