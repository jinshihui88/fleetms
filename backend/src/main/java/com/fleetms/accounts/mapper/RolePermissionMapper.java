package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.RolePermission;
import java.util.List;

public interface RolePermissionMapper extends BaseMapper<RolePermission> {
    default List<RolePermission> findByRoleIds(List<String> roleIds) {
        if (roleIds == null || roleIds.isEmpty()) return List.of();
        return selectList(Wrappers.<RolePermission>lambdaQuery().in(RolePermission::getRoleId, roleIds));
    }
}
