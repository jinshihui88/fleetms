package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.UserProfile;
import java.util.Optional;

public interface UserProfileMapper extends BaseMapper<UserProfile> {
    default Optional<UserProfile> findByUserIdAndOrganizationId(String userId, String organizationId) {
        return Optional.ofNullable(selectOne(Wrappers.<UserProfile>lambdaQuery()
                .eq(UserProfile::getUserId, userId)
                .eq(UserProfile::getOrganizationId, organizationId)
                .last("LIMIT 1")));
    }
}
