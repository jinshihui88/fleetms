package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.Organization;
import java.util.List;
import java.util.Optional;

public interface OrganizationMapper extends BaseMapper<Organization> {
    default Optional<Organization> findByPublicIdOrId(String key) {
        if (key == null) return Optional.empty();
        return Optional.ofNullable(selectOne(Wrappers.<Organization>lambdaQuery()
                .and(w -> w.eq(Organization::getPublicId, key).or().eq(Organization::getId, key))
                .last("LIMIT 1")));
    }

    default List<Organization> findAllOrdered() {
        return selectList(Wrappers.<Organization>lambdaQuery().orderByAsc(Organization::getName));
    }

    default List<String> findActiveIds() {
        return selectList(Wrappers.<Organization>lambdaQuery()
                        .select(Organization::getId)
                        .eq(Organization::getStatus, "active"))
                .stream().map(Organization::getId).toList();
    }
}
