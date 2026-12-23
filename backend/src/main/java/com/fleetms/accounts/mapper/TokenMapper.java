package com.fleetms.accounts.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.accounts.entity.Token;
import java.util.Optional;

public interface TokenMapper extends BaseMapper<Token> {
    default Optional<Token> findByJtiAndPurpose(String jti, String purpose) {
        return Optional.ofNullable(selectOne(Wrappers.<Token>lambdaQuery()
                .eq(Token::getJti, jti)
                .eq(Token::getPurpose, purpose)
                .last("LIMIT 1")));
    }
}
