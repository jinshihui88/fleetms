package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.User;
import java.util.Optional;

public interface UserMapper extends BaseMapper<User> {
    default Optional<User> findByEmail(String email) {
        if (email == null) return Optional.empty();
        return Optional.ofNullable(selectOne(Wrappers.<User>lambdaQuery()
                .apply("LOWER(email) = {0}", email.toLowerCase())
                .last("LIMIT 1")));
    }

    default boolean existsByEmail(String email) {
        if (email == null) return false;
        return selectCount(Wrappers.<User>lambdaQuery()
                .apply("LOWER(email) = {0}", email.toLowerCase())) > 0;
    }
}
