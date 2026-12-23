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
  if (!auth.superAdmin) { error.value = 'Platform staff access is required.'; return; }
  try {
    const res = await listResources('organization', { 'page[size]': 100 });
    orgs.value = res.rows;
  } catch (e: any) { error.value = e.message; }
});
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>Platform admin</h1><p>Cross-organization staff console</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-else class="grid grid-4" style="margin-bottom:16px">
      <div class="card kpi"><span class="kpi-label">Organizations</span><span class="kpi-value">{{ orgs.length }}</span></div>
      <div class="card kpi"><span class="kpi-label">Section</span><span class="kpi-value" style="font-size:18px">{{ section }}</span></div>
    </div>
    <div v-if="!error" class="card">
      <div class="card-header"><h3>Organizations</h3></div>
      <DataTable :rows="orgs" :columns="['name', 'public_id', 'currency', 'status']" />
    </div>
  </AppShell>
</template>
