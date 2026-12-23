package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("users")
public class User {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("email")
    private String email;
    @TableField("hashed_password")
    private String hashedPassword;
    @TableField("confirmed_at")
    private LocalDateTime confirmedAt;
    @TableField("is_super_admin")
    private Boolean superAdmin;
    @TableField("username")
    private String username;
}
