package com.fleetms.config;

import java.util.Set;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

/** Redis-backed replacement for FunWithFlags; all optional modules default to off. */
@Service
public class FeatureFlags {
    private static final String PREFIX = "fleetms:flag:";
    private static final Set<String> KNOWN = Set.of(
            "platform_admin", "billing", "public_api", "user_registration", "maintenance_mode");

    private final RedisTemplate<String, Object> redis;

    public FeatureFlags(RedisTemplate<String, Object> redis) {
        this.redis = redis;
    }

    public boolean enabled(String flag) {
        if (!KNOWN.contains(flag)) return false;
        try {
            return Boolean.TRUE.equals(redis.opsForValue().get(PREFIX + flag));
        } catch (RuntimeException ex) {
            return false;
        }
    }

    public void set(String flag, boolean enabled) {
        if (!KNOWN.contains(flag)) throw new IllegalArgumentException("Unknown feature flag: " + flag);
        redis.opsForValue().set(PREFIX + flag, enabled);
    }

    public Set<String> all() { return KNOWN; }
}
