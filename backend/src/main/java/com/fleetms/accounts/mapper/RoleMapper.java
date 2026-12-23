package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fleetms.accounts.entity.Role;
import java.util.List;

public interface RoleMapper extends BaseMapper<Role> {
    default List<Role> findByOrganizationId(String organizationId) {
        return selectList(com.baomidou.mybatisplus.core.toolkit.Wrappers.<Role>lambdaQuery()
                .eq(Role::getOrganizationId, organizationId));
    }
}
