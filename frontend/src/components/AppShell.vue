<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { NAV_GROUPS } from '../api/resources';
import { useAuthStore } from '../stores/auth';

const route = useRoute();
const router = useRouter();
const auth = useAuthStore();
const sidebarOpen = ref(false);
const search = ref('');
const orgId = computed(() => String(route.params.orgId || auth.currentOrg?.public_id || ''));

function toggleTheme() {
  const dark = document.documentElement.classList.toggle('dark');
  localStorage.setItem('color-theme', dark ? 'dark' : 'light');
}
function toggleSidebar() { sidebarOpen.value = !sidebarOpen.value; }
function onSearch(e: Event) {
  const q = (e.target as HTMLInputElement).value.trim();
  if (q) router.push(`/o/${orgId.value}/vehicles?q=${encodeURIComponent(q)}`);
}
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
  <div class="shell">
    <aside class="sidebar" :class="{ open: sidebarOpen }">
      <div class="sidebar-brand">
        <img src="/logo_light.svg" alt="FleetMS" />
        <span>FleetMS</span>
      </div>
      <div class="sidebar-org" v-if="auth.organizations.length">
        <label>Organization</label>
        <select :value="auth.currentOrg?.public_id" @change="onOrgChange">
          <option v-for="o in auth.organizations" :key="o.public_id" :value="o.public_id">{{ o.name }}</option>
        </select>
      </div>
      <nav>
        <template v-for="group in NAV_GROUPS" :key="group.title">
          <div class="nav-group">{{ group.title }}</div>
          <router-link
            v-for="item in group.items"
            :key="item.path"
            :to="`/o/${orgId}${item.path ? '/' + item.path : ''}`"
            class="nav-link"
            :class="{ active: route.path === `/o/${orgId}${item.path ? '/' + item.path : ''}` }"
            @click="sidebarOpen = false"
          >
            <span class="nav-dot"></span>{{ item.label }}
          </router-link>
        </template>
      </nav>
    </aside>

    <div class="main-area">
      <header class="topbar">
        <div class="topbar-left">
          <button class="icon-btn" title="Menu" @click="toggleSidebar">☰</button>
          <input class="topbar-search" type="search" placeholder="Search vehicles..." :value="search" @change="onSearch" />
        </div>
        <div class="topbar-right">
          <router-link :to="`/o/${orgId}/notifications`" class="icon-btn" title="Notifications">🔔</router-link>
          <button class="icon-btn" title="Toggle theme" @click="toggleTheme">◐</button>
          <router-link :to="`/o/${orgId}/settings`" class="btn btn-ghost btn-sm">{{ auth.email || 'Account' }}</router-link>
          <button class="btn btn-ghost btn-sm" @click="signOut">Sign out</button>
        </div>
      </header>
      <main class="content"><slot /></main>
    </div>
  </div>
</template>
