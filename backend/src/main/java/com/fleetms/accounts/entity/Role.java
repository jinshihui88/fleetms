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
    // 属性名不用 system：MySQL 中 SYSTEM 是保留字，MyBatis-Plus 生成别名 `AS system` 会导致语法错误
    @TableField("is_system")
    private Boolean isSystem;
    @TableField("organization_id")
    private String organizationId;
}
