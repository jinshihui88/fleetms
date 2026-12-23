package com.fleetms.config;

import com.fleetms.accounts.mapper.OrganizationMapper;
import com.fleetms.common.ApiException;
import com.fleetms.common.TenantContext;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Resolves the `x-organization` header to an organization ID, replacing the Elixir tenant schema. */
@Component
public class TenantFilter extends OncePerRequestFilter {
    private final OrganizationMapper organizations;

    public TenantFilter(OrganizationMapper organizations) {
        this.organizations = organizations;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        String header = request.getHeader("x-organization");
        if (header != null && !header.isBlank() && TenantContext.orgId() == null) {
            var org = organizations.findByPublicIdOrId(header)
                    .orElseThrow(() -> new ApiException(HttpStatus.FORBIDDEN, "Unknown organization."));
            if (!"active".equalsIgnoreCase(org.getStatus())) {
                throw new ApiException(HttpStatus.FORBIDDEN, "Organization is suspended.");
            }
            TenantContext.setOrg(org.getId(), org.getPublicId());
        }
        try {
            chain.doFilter(request, response);
        } finally {
            TenantContext.clear();
        }
    }
}
