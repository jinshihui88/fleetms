<script setup lang="ts">
import { computed, reactive, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { NAV_GROUPS } from '../api/resources';
import { useAuthStore } from '../stores/auth';

const route = useRoute();
const router = useRouter();
const auth = useAuthStore();
const sidebarOpen = ref(false);
const collapsed = ref(localStorage.getItem('fleetms.sidebar.collapsed') === '1');
const search = ref('');
const orgId = computed(() => String(route.params.orgId || auth.currentOrg?.public_id || ''));

function toggleTheme() {
  const dark = document.documentElement.classList.toggle('dark');
  localStorage.setItem('color-theme', dark ? 'dark' : 'light');
}
function toggleSidebar() {
  if (window.innerWidth <= 760) {
    sidebarOpen.value = !sidebarOpen.value;
    return;
  }
  collapsed.value = !collapsed.value;
  localStorage.setItem('fleetms.sidebar.collapsed', collapsed.value ? '1' : '0');
}
function onSearch(e: Event) {
  const q = (e.target as HTMLInputElement).value.trim();
  if (q) router.push(`/o/${orgId.value}/vehicles?q=${encodeURIComponent(q)}`);
}
const GROUP_STATE_KEY = 'fleetms.nav.groups';
function loadGroupState(): Record<string, boolean> {
  try { return JSON.parse(localStorage.getItem(GROUP_STATE_KEY) || '{}'); }
  catch { return {}; }
}
const groupState = reactive<Record<string, boolean>>(loadGroupState());
function saveGroupState() {
  localStorage.setItem(GROUP_STATE_KEY, JSON.stringify(groupState));
}
function isGroupOpen(title: string) { return groupState[title] !== false; }

// 设置类子路由（个人资料/组织/成员/角色/标签/账单等）统一高亮「设置」菜单
const SETTINGS_ROUTES = ['settings', 'profile', 'organization-settings', 'billing', 'users'];
function isActive(path: string) {
  const base = `/o/${orgId.value}${path ? '/' + path : ''}`;
  if (route.path === base) return true;
  if (path === 'settings') {
    const prefix = `/o/${orgId.value}/`;
    if (!route.path.startsWith(prefix)) return false;
    const rel = route.path.slice(prefix.length);
    return SETTINGS_ROUTES.some(r => rel === r || rel.startsWith(r + '/'));
  }
  return false;
}
function toggleGroup(title: string) {
  if (collapsed.value) {
    toggleSidebar();
    groupState[title] = true;
    saveGroupState();
    return;
  }
  groupState[title] = !isGroupOpen(title);
  saveGroupState();
}
watch(() => route.path, () => {
  for (const group of NAV_GROUPS) {
    const active = group.items.some(item => isActive(item.path));
    if (active && groupState[group.title] === false) {
      groupState[group.title] = true;
      saveGroupState();
    }
  }
}, { immediate: true });

function onOrgChange(e: Event) {
  const pub = (e.target as HTMLSelectElement).value;
  auth.selectOrg(pub);
  router.push(`/o/${pub}`);
}
function signOut() {
  auth.logout();
  router.push('/sign-in');
}
</script>

<template>
  <div class="shell" :class="{ 'sidebar-collapsed': collapsed }">
    <aside class="sidebar" :class="{ open: sidebarOpen, collapsed }">
      <div class="sidebar-brand" title="点击收起/展开菜单" @click="toggleSidebar">
        <img src="/logo_light.svg" alt="FleetMS" />
        <span>FleetMS</span>
      </div>
      <div class="sidebar-org" v-if="auth.organizations.length">
        <label>组织</label>
        <select :value="auth.currentOrg?.public_id" @change="onOrgChange">
          <option v-for="o in auth.organizations" :key="o.public_id" :value="o.public_id">{{ o.name }}</option>
        </select>
      </div>
      <nav>
        <div v-for="group in NAV_GROUPS" :key="group.title" class="nav-section">
          <button
            type="button"
            class="nav-group-toggle"
            :title="group.title"
            :aria-expanded="isGroupOpen(group.title)"
            @click="toggleGroup(group.title)"
          >
            <span class="nav-group-label">{{ group.title }}</span>
            <span class="nav-caret" :class="{ open: isGroupOpen(group.title) }">▸</span>
          </button>
          <div v-show="collapsed || isGroupOpen(group.title)" class="nav-group-items">
            <router-link
              v-for="item in group.items"
              :key="item.path"
              :to="`/o/${orgId}${item.path ? '/' + item.path : ''}`"
              class="nav-link"
              :class="{ active: isActive(item.path) }"
              :title="item.label"
              @click="sidebarOpen = false"
            >
              <span class="nav-dot"></span>
              <span class="nav-text">{{ item.label }}</span>
              <span class="nav-short">{{ item.label.slice(0, 1) }}</span>
            </router-link>
          </div>
        </div>
      </nav>
    </aside>

    <div class="main-area">
      <header class="topbar">
        <div class="topbar-left">
          <button class="icon-btn" :title="collapsed ? '展开菜单' : '收起菜单'" @click="toggleSidebar">☰</button>
          <input class="topbar-search" type="search" placeholder="搜索车辆..." :value="search" @change="onSearch" />
        </div>
        <div class="topbar-right">
          <router-link :to="`/o/${orgId}/notifications`" class="icon-btn" title="通知">🔔</router-link>
          <button class="icon-btn" title="切换主题" @click="toggleTheme">◐</button>
          <router-link :to="`/o/${orgId}/settings`" class="btn btn-ghost btn-sm">{{ auth.email || '账号' }}</router-link>
          <button class="btn btn-ghost btn-sm" @click="signOut">退出登录</button>
        </div>
      </header>
      <main class="content"><slot /></main>
    </div>
  </div>
</template>
