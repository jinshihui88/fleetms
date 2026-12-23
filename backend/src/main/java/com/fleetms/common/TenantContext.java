package com.fleetms.common;

import java.util.Collections;
import java.util.Set;

/** Request-scoped tenant and actor context backed by a ThreadLocal. */
public final class TenantContext {
    private static final ThreadLocal<String> ORG_ID = new ThreadLocal<>();
    private static final ThreadLocal<String> ORG_PUBLIC_ID = new ThreadLocal<>();
    private static final ThreadLocal<String> USER_ID = new ThreadLocal<>();
    private static final ThreadLocal<Set<String>> PERMISSIONS = new ThreadLocal<>();

    private TenantContext() {}

    public static void set(String orgId, String orgPublicId, String userId, Set<String> permissions) {
        ORG_ID.set(orgId);
        ORG_PUBLIC_ID.set(orgPublicId);
        USER_ID.set(userId);
        PERMISSIONS.set(permissions == null ? Collections.emptySet() : permissions);
    }

    public static String orgId() { return ORG_ID.get(); }
    public static String orgPublicId() { return ORG_PUBLIC_ID.get(); }
    public static String userId() { return USER_ID.get(); }
    public static Set<String> permissions() {
        return PERMISSIONS.get() == null ? Collections.emptySet() : PERMISSIONS.get();
    }
    public static void setOrg(String orgId, String orgPublicId) {
        ORG_ID.set(orgId);
        ORG_PUBLIC_ID.set(orgPublicId);
    }
    public static void setUser(String userId, Set<String> permissions) {
        USER_ID.set(userId);
        PERMISSIONS.set(permissions == null ? Collections.emptySet() : permissions);
    }
    public static void clear() {
        ORG_ID.remove();
        ORG_PUBLIC_ID.remove();
        USER_ID.remove();
        PERMISSIONS.remove();
    }
}
