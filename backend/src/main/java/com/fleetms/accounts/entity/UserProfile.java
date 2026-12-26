package com.fleetms.accounts.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDate;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("user_profiles")
public class UserProfile {
    @TableId(value = "id", type = IdType.ASSIGN_UUID)
    private String id;
    @TableField("user_id")
    private String userId;
    @TableField("organization_id")
    private String organizationId;
    @TableField("first_name")
    private String firstName;
    @TableField("last_name")
    private String lastName;
    @TableField("other_name")
    private String otherName;
    @TableField("phone_number")
    private String phoneNumber;
    @TableField("secondary_phone_number")
    private String secondaryPhoneNumber;
    @TableField("date_of_birth")
    private LocalDate dateOfBirth;
    @TableField("address")
    private String address;
    @TableField("city")
    private String city;
    @TableField("state")
    private String state;
    @TableField("postal_code")
    private String postalCode;
    @TableField("profile_photo")
    private String profilePhoto;
    @TableField("inserted_at")
    private LocalDateTime insertedAt;
    @TableField("updated_at")
    private LocalDateTime updatedAt;
}
