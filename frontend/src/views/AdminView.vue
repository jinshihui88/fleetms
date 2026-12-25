<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import { listResources } from '../api/client';
import { useAuthStore } from '../stores/auth';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';

const route = useRoute();
const auth = useAuthStore();
const section = computed(() => String(route.params.section || 'dashboard'));
const orgs = ref<any[]>([]);
const error = ref('');
onMounted(async () => {
  if (!auth.superAdmin) { error.value = '需要平台管理员权限。'; return; }
  try {
    const res = await listResources('organization', { 'page[size]': 100 });
    orgs.value = res.rows;
  } catch (e: any) { error.value = e.message; }
});
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>平台管理</h1><p>跨组织管理平台</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-else class="grid grid-4" style="margin-bottom:16px">
      <div class="card kpi"><span class="kpi-label">组织数量</span><span class="kpi-value">{{ orgs.length }}</span></div>
      <div class="card kpi"><span class="kpi-label">当前模块</span><span class="kpi-value" style="font-size:18px">{{ section }}</span></div>
    </div>
    <div v-if="!error" class="card">
      <div class="card-header"><h3>组织列表</h3></div>
      <DataTable :rows="orgs" :columns="['name', 'public_id', 'currency', 'status']" />
    </div>
  </AppShell>
</template>
