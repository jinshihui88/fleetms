<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { deleteResource, getResource, listResources, updateResource } from '../api/client';
import { ensureLookups, lookupName } from '../api/lookups';
import { RESOURCES } from '../api/resources';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';

const props = defineProps<{ resourceType: string }>();
const route = useRoute();
const router = useRouter();
const cfg = computed(() => RESOURCES[props.resourceType]);
const orgId = computed(() => String(route.params.orgId || ''));
const id = computed(() => String(route.params.id || ''));
const record = ref<Record<string, any>>({});
const error = ref('');
const related = ref<Record<string, Record<string, any>[]>>({});
const activeTab = ref('details');
const tick = ref(0);

function displayField(key: string, value: any): string {
  void tick.value;
  if (value === null || value === undefined || value === '') return '—';
  const name = lookupName(key, value);
  if (name) return name;
  if (key.endsWith('_id') && /^[0-9a-f]{8}-/i.test(String(value))) return '未关联';
  if (typeof value === 'boolean') return value ? '是' : '否';
  if (typeof value === 'number') return Number.isInteger(value) ? String(value) : value.toFixed(2);
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) return value.slice(0, 16).replace('T', ' ');
  return String(value);
}

const RELATED: Record<string, string[]> = {
  vehicle: ['work-order', 'issue', 'fuel-entry', 'vehicle-renewal', 'vehicle-assignment'],
  'work-order': ['issue'],
  issue: ['work-order']
};

onMounted(async () => {
  try {
    record.value = await getResource(cfg.value.type, id.value);
    await ensureLookups(cfg.value.fields.map(f => f.key));
    tick.value++;
    for (const type of RELATED[cfg.value.type] || []) {
      const res = await listResources(type, { 'filter[vehicle_id]': id.value, 'page[size]': 50 });
      related.value[type] = res.rows;
    }
  } catch (e: any) { error.value = e.message; }
});

async function setStatus(status: string) {
  try { record.value = await updateResource(cfg.value.type, id.value, { status }); }
  catch (e: any) { error.value = e.message; }
}
async function remove() {
  if (!confirm('确定删除这条记录吗？')) return;
  try {
    await deleteResource(cfg.value.type, id.value);
    router.push(`/o/${orgId.value}/${cfg.value.path}`);
  } catch (e: any) { error.value = e.message; }
}
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div>
        <h1>{{ record.name || record.title || record.work_order_number || `#${id.slice(0, 8)}` }}</h1>
        <p>{{ cfg.title }} · {{ id }}</p>
      </div>
      <div style="display:flex;gap:8px">
        <router-link :to="`/o/${orgId}/${cfg.path}`" class="btn btn-ghost">返回</router-link>
        <router-link :to="`/o/${orgId}/${cfg.path}/${id}/edit`" class="btn btn-primary">编辑</router-link>
        <button class="btn btn-danger" @click="remove">删除</button>
      </div>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div class="tabs">
      <button class="tab" :class="{ active: activeTab === 'details' }" @click="activeTab = 'details'">详情</button>
      <button v-for="type in (RELATED[cfg.type] || [])" :key="type" class="tab"
              :class="{ active: activeTab === type }" @click="activeTab = type">
        {{ RESOURCES[type]?.title || type }}（{{ related[type]?.length || 0 }}）
      </button>
    </div>
    <div v-if="activeTab === 'details'" class="card">
      <div v-if="record.status" style="margin-bottom:14px;display:flex;gap:8px;align-items:center">
        <span>状态：</span><span class="badge badge-brand">{{ record.status }}</span>
        <button v-if="cfg.type === 'work-order' && record.status !== '已完成'" class="btn btn-sm btn-primary" @click="setStatus('已完成')">标记完工</button>
        <button v-if="cfg.type === 'issue' && record.status !== '已解决'" class="btn btn-sm btn-primary" @click="setStatus('已解决')">标记解决</button>
      </div>
      <div class="list-row" v-for="field in cfg.fields" :key="field.key">
        <span class="list-sub" style="min-width:180px">{{ field.label }}</span>
        <span>{{ displayField(field.key, record[field.key]) }}</span>
      </div>
    </div>
    <div v-else class="card">
      <DataTable :rows="related[activeTab] || []" :columns="RESOURCES[activeTab]?.columns || ['id']" />
    </div>
  </AppShell>
</template>
