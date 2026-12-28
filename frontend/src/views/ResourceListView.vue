<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { createResource, deleteResource, listResources, updateResource } from '../api/client';
import { RESOURCES } from '../api/resources';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';
import ResourceForm from '../components/ResourceForm.vue';

const props = defineProps<{ resourceType: string; create?: boolean; edit?: boolean }>();
const route = useRoute();
const router = useRouter();
const cfg = computed(() => RESOURCES[props.resourceType]);
const orgId = computed(() => String(route.params.orgId || ''));
const basePath = computed(() => `/o/${orgId.value}/${cfg.value.path}`);
const rows = ref<Record<string, any>[]>([]);
const meta = ref<Record<string, any>>({});
const loading = ref(false);
const error = ref('');
const q = ref(String(route.query.q || ''));
const sort = ref('');
const page = ref(1);
const size = ref(25);
const filters = reactive<Record<string, string>>({});

/** 初始化筛选条件：全部默认为空值，对应「xxx：全部」选项 */
function initFilters() {
  Object.keys(filters).forEach(k => delete filters[k]);
  for (const flt of RESOURCES[props.resourceType]?.filters || []) filters[flt.key] = '';
}
initFilters();
const modalOpen = ref(false);
const editingId = ref<string | null>(null);
const form = reactive<Record<string, any>>({});
const busy = ref(false);

async function load() {
  loading.value = true;
  error.value = '';
  const params: Record<string, string | number> = {
    'page[number]': page.value, 'page[size]': size.value
  };
  if (q.value) params.q = q.value;
  if (sort.value) params.sort = sort.value;
  Object.entries(filters).forEach(([k, v]) => { if (v) params[`filter[${k}]`] = v; });
  try {
    const res = await listResources(cfg.value.type, params);
    rows.value = res.rows;
    meta.value = res.meta;
  } catch (e: any) { error.value = e.message; }
  finally { loading.value = false; }
}
onMounted(() => {
  load();
  if (props.create) openCreate();
  if (props.edit && route.params.id) openEdit(String(route.params.id));
});
watch(() => route.params.id, id => {
  if (props.edit && id) openEdit(String(id));
});
// 同类列表路由之间切换时组件会被复用，需重置筛选（回到「全部」）并重新加载
watch(() => props.resourceType, () => {
  initFilters();
  q.value = String(route.query.q || '');
  page.value = 1;
  load();
});

function openCreate() {
  editingId.value = null;
  Object.keys(form).forEach(k => delete form[k]);
  modalOpen.value = true;
}
async function openEdit(id: string) {
  try {
    const res = await listResources(cfg.value.type, { 'filter[id]': id });
    Object.assign(form, res.rows[0] || {});
    editingId.value = id;
    modalOpen.value = true;
  } catch (e: any) { error.value = e.message; }
}
/** 查看：配置了独立详情页的资源跳转详情页，其余资源保持原有编辑弹窗行为 */
function onOpen(row: Record<string, any>) {
  if (cfg.value.viewPage) {
    router.push(`${basePath.value}/${row.id}`);
    return;
  }
  editingId.value = row.id;
  Object.keys(form).forEach(k => delete form[k]);
  Object.assign(form, row);
  modalOpen.value = true;
}
async function save() {
  busy.value = true;
  error.value = '';
  try {
    const payload: Record<string, any> = {};
    cfg.value.fields.forEach(field => {
      if (form[field.key] !== undefined && form[field.key] !== '') payload[field.key] = form[field.key];
    });
    if (editingId.value) await updateResource(cfg.value.type, editingId.value, payload);
    else await createResource(cfg.value.type, payload);
    modalOpen.value = false;
    if (props.create || props.edit) router.push(basePath.value);
    await load();
  } catch (e: any) { error.value = e.message; }
  finally { busy.value = false; }
}
async function remove(row: Record<string, any>) {
  if (!confirm(`确定删除${cfg.value.title}「${row.name || row.title || row.id}」吗？`)) return;
  try { await deleteResource(cfg.value.type, row.id); await load(); }
  catch (e: any) { error.value = e.message; }
}
function onSort(key: string) {
  sort.value = sort.value === key ? `-${key}` : key;
  load();
}
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>{{ cfg.title }}</h1><p>管理本组织下的{{ cfg.title }}</p></div>
      <button class="btn btn-primary" @click="openCreate">+ 新增{{ cfg.title }}</button>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div class="card">
      <div class="toolbar">
        <input v-model="q" type="search" placeholder="搜索..." style="min-width:220px" @keyup.enter="page = 1; load()" />
        <template v-for="flt in cfg.filters" :key="flt.key">
          <select v-model="filters[flt.key]" @change="page = 1; load()">
            <option value="">{{ flt.label }}：全部</option>
            <option v-for="opt in flt.options" :key="opt" :value="opt">{{ opt }}</option>
          </select>
        </template>
        <span class="spacer"></span>
        <button class="btn btn-ghost btn-sm" @click="load">刷新</button>
      </div>
      <DataTable
        :rows="rows" :columns="cfg.columns" :base-path="cfg.showLink ? basePath : undefined"
        @sort="onSort" @open="onOpen"
      />
      <div class="pagination">
        <span>共 {{ meta.total ?? rows.length }} 条记录 · 第 {{ page }} / {{ meta.pages || 1 }} 页</span>
        <div class="pagination-btns">
          <button class="btn btn-ghost btn-sm" :disabled="page <= 1" @click="page--; load()">上一页</button>
          <button class="btn btn-ghost btn-sm" :disabled="page >= (meta.pages || 1)" @click="page++; load()">下一页</button>
        </div>
      </div>
    </div>

    <div v-if="modalOpen" class="modal-backdrop" @click.self="modalOpen = false">
      <div class="modal">
        <div class="modal-header">
          <h3>{{ editingId ? '编辑' : '新增' }}{{ cfg.title }}</h3>
          <button class="icon-btn" @click="modalOpen = false">✕</button>
        </div>
        <div class="modal-body"><ResourceForm :fields="cfg.fields" v-model="form" /></div>
        <div class="modal-footer">
          <button class="btn btn-ghost" @click="modalOpen = false">取消</button>
          <button class="btn btn-primary" :disabled="busy" @click="save">{{ busy ? '保存中...' : '保存' }}</button>
        </div>
      </div>
    </div>
  </AppShell>
</template>
