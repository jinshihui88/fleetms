package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fleetms.accounts.entity.ApiKey;
import java.util.Optional;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

public interface ApiKeyMapper extends BaseMapper<ApiKey> {
    @Select("SELECT * FROM api_keys WHERE api_key_hash = #{hash} LIMIT 1")
    ApiKey findByHash(@Param("hash") byte[] hash);

    default Optional<ApiKey> findOptionalByHash(byte[] hash) {
        return Optional.ofNullable(findByHash(hash));
    }
}
