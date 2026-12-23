package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.UserOrganization;
import java.util.List;
import java.util.Optional;

public interface UserOrganizationMapper extends BaseMapper<UserOrganization> {
    default List<UserOrganization> findByUserIdAndStatus(String userId, String status) {
        return selectList(Wrappers.<UserOrganization>lambdaQuery()
                .eq(UserOrganization::getUserId, userId)
                .eq(UserOrganization::getStatus, status));
    }

    default Optional<UserOrganization> findByUserIdAndOrganizationId(String userId, String organizationId) {
        return Optional.ofNullable(selectOne(Wrappers.<UserOrganization>lambdaQuery()
                .eq(UserOrganization::getUserId, userId)
                .eq(UserOrganization::getOrganizationId, organizationId)
                .last("LIMIT 1")));
    }

    default List<UserOrganization> findByOrganizationId(String organizationId) {
        return selectList(Wrappers.<UserOrganization>lambdaQuery()
                .eq(UserOrganization::getOrganizationId, organizationId));
    }
}
