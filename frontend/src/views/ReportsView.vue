<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue';
import { useRoute } from 'vue-router';
import { apiFetch } from '../api/client';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';

const route = useRoute();
const orgId = computed(() => String(route.params.orgId || ''));
const kinds = [
  { key: 'maintenance', label: 'Maintenance' },
  { key: 'cost-of-ownership', label: 'Cost of Ownership' },
  { key: 'fuel', label: 'Fuel' },
  { key: 'roster', label: 'Driver Roster' }
];
const active = ref(kinds.some(k => k.key === route.params.kind) ? String(route.params.kind) : 'maintenance');
const rows = ref<Record<string, any>[]>([]);
const error = ref('');
const columns = computed(() => rows.value.length ? Object.keys(rows.value[0]) : []);

async function load() {
  error.value = '';
  try {
    const doc = await apiFetch<{ data: Record<string, any>[] }>(`/api/v1/reports/${active.value}`);
    rows.value = doc.data || [];
  } catch (e: any) { error.value = e.message; }
}
onMounted(load);
watch(active, load);
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>Reports</h1><p>Operational and financial reports across your fleet</p></div>
      <a class="btn btn-primary" :href="`/o/${orgId}/reports/${active}.csv`" download>Download CSV</a>
    </div>
    <div class="tabs">
      <button v-for="k in kinds" :key="k.key" class="tab" :class="{ active: active === k.key }" @click="active = k.key">{{ k.label }}</button>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div class="card"><DataTable :rows="rows" :columns="columns" /></div>
  </AppShell>
</template>
