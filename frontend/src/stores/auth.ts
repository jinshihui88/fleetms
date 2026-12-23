import { defineStore } from 'pinia';
import { computed, ref } from 'vue';
import { apiFetch, getOrg, getToken, setOrg, setToken } from '../api/client';

export interface Organization {
  id: string;
  public_id: string;
  name: string;
  owner: boolean;
  permissions: string[];
}

interface SessionResponse {
  token: string;
  token_type: string;
  user_id: string;
  organizations: Organization[];
}

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(getToken());
  const userId = ref<string | null>(null);
  const email = ref<string>('');
  const username = ref<string>('');
  const superAdmin = ref(false);
  const organizations = ref<Organization[]>([]);
  const currentOrgPublicId = ref<string | null>(getOrg());

  const currentOrg = computed(() =>
    organizations.value.find(o => o.public_id === currentOrgPublicId.value) || organizations.value[0] || null
  );
  const permissions = computed(() => new Set(currentOrg.value?.permissions || []));

  async function loadSession() {
    if (!token.value) return;
    try {
      const me = await apiFetch<any>('/api/v1/me');
      email.value = me.email || '';
      username.value = me.username || '';
      superAdmin.value = !!me.is_super_admin;
      organizations.value = me.organizations || [];
      if (!currentOrg.value && organizations.value.length) selectOrg(organizations.value[0].public_id);
    } catch {
      logout();
    }
  }

  async function login(credentials: { email: string; password: string }) {
    const res = await apiFetch<SessionResponse>('/api/v1/sign-in', {
      method: 'POST',
      body: JSON.stringify(credentials)
    });
    token.value = res.token;
    userId.value = res.user_id;
    organizations.value = res.organizations || [];
    setToken(res.token);
    selectOrg(organizations.value[0]?.public_id || null);
    await loadSession();
  }

  async function register(payload: { email: string; password: string; name: string }) {
    await apiFetch('/api/v1/register', { method: 'POST', body: JSON.stringify(payload) });
  }

  async function createOrganization(name: string) {
    const doc = await apiFetch<any>('/api/v1/organizations', {
      method: 'POST', body: JSON.stringify({ name })
    });
    await loadSession();
    selectOrg(doc.data?.attributes?.public_id || null);
    return doc.data?.attributes;
  }

  function selectOrg(publicId: string | null) {
    currentOrgPublicId.value = publicId;
    setOrg(publicId);
  }

  function hasPermission(name: string): boolean {
    return superAdmin.value || permissions.value.has(name);
  }

  function logout() {
    token.value = null;
    userId.value = null;
    organizations.value = [];
    setToken(null);
    setOrg(null);
  }

  return {
    token, userId, email, username, superAdmin, organizations, currentOrgPublicId,
    currentOrg, permissions, loadSession, login, register, createOrganization,
    selectOrg, hasPermission, logout
  };
});
