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
const message = ref('');
const related = ref<Record<string, Record<string, any>[]>>({});
const activeTab = ref('details');
const tick = ref(0);

const EXTRA_FIELDS: Record<string, Array<{ key: string; label: string }>> = {
  issue: [
    { key: 'reported_at', label: '上报时间' },
    { key: 'resolved_at', label: '解决时间' },
    { key: 'closed_at', label: '关闭时间' }
  ]
};

const heading = computed(() => {
  const r = record.value;
  if (cfg.value.type === 'issue') {
    return r.issue_number ? `#${r.issue_number} ${r.title || ''}`.trim() : (r.title || `故障 #${id.value.slice(0, 8)}`);
  }
  return r.name || r.title || r.work_order_number || `#${id.value.slice(0, 8)}`;
});
const subtitle = computed(() => {
  const r = record.value;
  if (cfg.value.type === 'issue' && r.issue_number) return `${cfg.value.title} · 故障编号 ${r.issue_number}`;
  return `${cfg.value.title} · ${id.value}`;
});
const detailFields = computed(() => {
  const base = cfg.value.fields.map(f => ({ key: f.key, label: f.label }));
  const extras = (EXTRA_FIELDS[cfg.value.type] || []).filter(e => !base.some(b => b.key === e.key));
  const descIdx = base.findIndex(f => f.key === 'description');
  if (descIdx === -1) return [...base, ...extras];
  return [...base.slice(0, descIdx), ...extras, ...base.slice(descIdx)];
});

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

function badgeClass(key: string, value: any): string {
  const s = String(value || '');
  if (key === 'priority') {
    if (['紧急', '高'].includes(s)) return 'badge badge-danger';
    if (s === '中') return 'badge badge-warning';
    return 'badge badge-info';
  }
  if (key === 'status') {
    if (['已解决', '已完成', '已发布', '通过', '正常', '在用'].includes(s)) return 'badge badge-success';
    if (['待处理', '处理中', '已提交', '草稿', '维保中'].includes(s)) return 'badge badge-warning';
    if (['已关闭', '已取消', '未通过', '已归档', '停运'].includes(s)) return 'badge badge-danger';
    return 'badge badge-info';
  }
  return 'badge badge-info';
}

function isLongField(key: string): boolean {
  return ['description', 'notes', 'comments'].includes(key);
}

const RELATED: Record<string, string[]> = {
  vehicle: ['work-order', 'issue', 'fuel-entry', 'vehicle-renewal', 'vehicle-assignment'],
  'work-order': ['issue'],
  issue: ['work-order']
};

function relatedQuery(type: string, rec: Record<string, any>): Record<string, string | number> {
  if (cfg.value.type === 'issue' && type === 'work-order') {
    return rec.vehicle_id ? { 'filter[vehicle_id]': rec.vehicle_id, 'page[size]': 50 } : {};
  }
  if (cfg.value.type === 'work-order' && type === 'issue') {
    return { 'filter[work_order_id]': rec.id, 'page[size]': 50 };
  }
  return { 'filter[vehicle_id]': rec.id, 'page[size]': 50 };
}

onMounted(async () => {
  try {
    record.value = await getResource(cfg.value.type, id.value);
    await ensureLookups(cfg.value.fields.map(f => f.key));
    tick.value++;
    for (const type of RELATED[cfg.value.type] || []) {
      const params = relatedQuery(type, record.value);
      const filterValue = params['filter[vehicle_id]'] ?? params['filter[work_order_id]'];
      if (!filterValue) {
        related.value[type] = [];
        continue;
      }
      try {
        const res = await listResources(type, params);
        related.value[type] = res.rows;
      } catch {
        related.value[type] = [];
      }
    }
  } catch (e: any) { error.value = e.message; }
});

async function setStatus(status: string) {
  error.value = ''; message.value = '';
  try {
    record.value = await updateResource(cfg.value.type, id.value, { status });
    message.value = `状态已更新为「${status}」。`;
  } catch (e: any) { error.value = e.message; }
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
        <h1>{{ heading }}</h1>
        <p>{{ subtitle }}</p>
      </div>
      <div style="display:flex;gap:8px">
        <router-link :to="`/o/${orgId}/${cfg.path}`" class="btn btn-ghost">返回</router-link>
        <router-link :to="`/o/${orgId}/${cfg.path}/${id}/edit`" class="btn btn-primary">编辑</router-link>
        <button class="btn btn-danger" @click="remove">删除</button>
      </div>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="message" class="alert alert-success">{{ message }}</div>
    <div class="tabs">
      <button class="tab" :class="{ active: activeTab === 'details' }" @click="activeTab = 'details'">详情</button>
      <button v-for="type in (RELATED[cfg.type] || [])" :key="type" class="tab"
              :class="{ active: activeTab === type }" @click="activeTab = type">
        {{ RESOURCES[type]?.title || type }}（{{ related[type]?.length || 0 }}）
      </button>
    </div>
    <div v-if="activeTab === 'details'" class="card">
      <div v-if="record.status" class="detail-status-bar">
        <span class="detail-status-item">
          <span class="list-sub">状态</span>
          <span :class="badgeClass('status', record.status)">{{ record.status }}</span>
        </span>
        <span v-if="record.priority" class="detail-status-item">
          <span class="list-sub">优先级</span>
          <span :class="badgeClass('priority', record.priority)">{{ record.priority }}</span>
        </span>
        <span style="flex:1"></span>
        <button v-if="cfg.type === 'work-order' && record.status !== '已完成'" class="btn btn-sm btn-primary" @click="setStatus('已完成')">标记完工</button>
        <button v-if="cfg.type === 'issue' && record.status !== '已解决' && record.status !== '已关闭'" class="btn btn-sm btn-primary" @click="setStatus('已解决')">标记解决</button>
        <button v-if="cfg.type === 'issue' && record.status !== '已关闭'" class="btn btn-sm btn-ghost" @click="setStatus('已关闭')">标记关闭</button>
      </div>
      <div class="detail-grid">
        <div v-for="field in detailFields" :key="field.key" class="detail-item" :class="{ full: isLongField(field.key) }">
          <span class="detail-label">{{ field.label }}</span>
          <div class="detail-value">
            <span v-if="field.key === 'status' || field.key === 'priority'" :class="badgeClass(field.key, record[field.key])">{{ displayField(field.key, record[field.key]) }}</span>
            <span v-else class="detail-text">{{ displayField(field.key, record[field.key]) }}</span>
          </div>
        </div>
      </div>
    </div>
    <div v-else class="card">
      <DataTable :rows="related[activeTab] || []" :columns="RESOURCES[activeTab]?.columns || ['id']" />
    </div>
  </AppShell>
</template>

<style scoped>
.detail-status-bar { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; padding-bottom: 14px; margin-bottom: 16px; border-bottom: 1px dashed var(--border); }
.detail-status-item { display: inline-flex; align-items: center; gap: 6px; }
.detail-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 0 24px; }
.detail-item { display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--border); font-size: 13px; min-width: 0; }
.detail-item.full { grid-column: 1 / -1; }
.detail-label { width: 92px; flex: 0 0 auto; color: var(--text-muted); font-size: 12px; }
.detail-value { flex: 1; min-width: 0; }
.detail-text { white-space: pre-wrap; word-break: break-word; line-height: 1.7; }
@media (max-width: 760px) {
  .detail-grid { grid-template-columns: 1fr; }
}
</style>
