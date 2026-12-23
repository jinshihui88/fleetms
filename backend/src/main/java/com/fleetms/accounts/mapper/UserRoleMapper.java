package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.UserRole;
import java.util.List;

public interface UserRoleMapper extends BaseMapper<UserRole> {
    default List<UserRole> findByUserIdAndOrganizationId(String userId, String organizationId) {
        return selectList(Wrappers.<UserRole>lambdaQuery()
                .eq(UserRole::getUserId, userId)
                .eq(UserRole::getOrganizationId, organizationId));
    }

    default List<String> findRoleIds(String userId, String organizationId) {
        return findByUserIdAndOrganizationId(userId, organizationId).stream().map(UserRole::getRoleId).toList();
    }
}
