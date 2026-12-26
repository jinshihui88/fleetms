<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue';
import { apiFetch, createResource, deleteResource, listResources, updateResource } from '../api/client';
import { RESOURCES } from '../api/resources';
import { useAuthStore } from '../stores/auth';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';
import ResourceForm from '../components/ResourceForm.vue';

const props = defineProps<{ tab?: string }>();
const auth = useAuthStore();
const tab = ref(props.tab || 'profile');
// 设置类路由（settings / profile / organization-settings 等）复用同一组件，路由切换时同步标签页
watch(() => props.tab, next => {
  if (next) tab.value = next;
});

const PROFILE_FIELDS = [
  'first_name', 'last_name', 'other_name', 'date_of_birth',
  'phone_number', 'secondary_phone_number',
  'address', 'city', 'state', 'postal_code'
] as const;

function emptyProfile(): Record<string, string> {
  return {
    first_name: '', last_name: '', other_name: '', date_of_birth: '',
    phone_number: '', secondary_phone_number: '',
    address: '', city: '', state: '', postal_code: ''
  };
}

const me = ref<any>(null);
const profileId = ref<string | null>(null);
const profile = ref<any>(emptyProfile());
const profileLoading = ref(true);
const savingProfile = ref(false);
const savingOrg = ref(false);
const orgForm = ref<any>({ name: '', currency: '', timezone: '', unit_system: '', date_format: '' });
const orgMeta = ref<{ public_id: string; account_type: string; status: string }>({ public_id: '', account_type: '', status: '' });
const CURRENCY_OPTIONS = ['人民币', '美元', '欧元', '英镑', '克瓦查'];
const TIMEZONE_OPTIONS = ['UTC', 'Asia/Shanghai', 'Asia/Hong_Kong', 'Africa/Lusaka'];
const UNIT_OPTIONS = ['公制', '英制'];
const DATE_FORMAT_OPTIONS = ['YYYY-MM-DD', 'YYYY/MM/DD', 'DD/MM/YYYY', 'MM/DD/YYYY'];
const members = ref<any[]>([]);
const roleRows = ref<any[]>([]);
const tagRows = ref<any[]>([]);
const embeddedOpen = ref(false);
const embeddedType = ref<'role' | 'tag'>('role');
const embeddedEditingId = ref<string | null>(null);
const embeddedForm = ref<Record<string, any>>({});
const embeddedBusy = ref(false);
const embeddedCfg = computed(() => RESOURCES[embeddedType.value]);
const passwordForm = ref({ current: '', new: '' });
/* 成员详情弹窗 */
const memberOpen = ref(false);
const memberDetail = ref<any>(null);
const memberLoading = ref(false);
const memberError = ref('');
const message = ref('');
const error = ref('');
const theme = ref(localStorage.getItem('app-theme') || 'midnight');
const THEMES = [
  { id: 'midnight', name: '午夜深蓝', desc: '默认主题，深邃藏蓝搭配浅灰背景，适合长时间办公。', brand: '#001a72', brandSoft: '#d3ddf6', sidebar: '#04103b', bg: '#f8fafc' },
  { id: 'forest', name: '森林绿', desc: '低饱和绿色强调色，视觉柔和，适合调度与现场团队。', brand: '#047857', brandSoft: '#d1fae5', sidebar: '#022c22', bg: '#f8fafc' },
  { id: 'enterprise', name: '商务石板', desc: '中性石板灰配色，克制沉稳，适合对外汇报与演示场景。', brand: '#1e293b', brandSoft: '#e2e8f0', sidebar: '#0f172a', bg: '#f8fafc' }
];

function joinName(first: string, last: string): string {
  const f = (first || '').trim();
  const l = (last || '').trim();
  if (!f && !l) return '';
  const ascii = /^[\x00-\x7F]+$/.test(f) && /^[\x00-\x7F]+$/.test(l);
  return ascii ? [f, l].filter(Boolean).join(' ') : `${f}${l}`;
}

const displayName = computed(() =>
  joinName(profile.value.first_name, profile.value.last_name) || auth.username || auth.email || '用户'
);
const avatarText = computed(() => (displayName.value || '?').trim().slice(0, 1).toUpperCase());
const locationText = computed(() =>
  [profile.value.city, profile.value.state].map((s: string) => (s || '').trim()).filter(Boolean).join(' · ') || '未填写'
);
const orgAvatar = computed(() => (orgForm.value.name || auth.currentOrg?.name || '组').trim().slice(0, 1).toUpperCase());
const orgStatusText = computed(() => {
  const s = orgMeta.value.status;
  return !s || s === 'active' || s === '正常' ? '正常' : s;
});

/** 读取当前用户与其在本组织下的个人资料，回填表单 */
async function loadProfile() {
  profileLoading.value = true;
  try {
    const meDoc: any = await apiFetch('/api/v1/me');
    me.value = meDoc;
    profileId.value = null;
    const next = emptyProfile();
    if (meDoc?.id) {
      const { rows } = await listResources('user-profile', { 'filter[user_id]': meDoc.id, 'page[size]': 1 });
      const row = rows[0];
      if (row) {
        profileId.value = row.id;
        for (const key of PROFILE_FIELDS) {
          const value = row[key];
          if (value === null || value === undefined) continue;
          next[key] = key === 'date_of_birth' ? String(value).slice(0, 10) : String(value);
        }
      }
    }
    profile.value = next;
  } catch (e: any) {
    error.value = e.message;
  } finally {
    profileLoading.value = false;
  }
}

onMounted(async () => {
  await loadProfile();
  await loadOrg();
  try {
    const doc = await apiFetch<any>('/api/v1/members');
    members.value = (doc.data || []).map((m: any) => ({ id: m.id, ...(m.attributes || {}) }));
  } catch { /* optional */ }
  try {
    const [roles, tags] = await Promise.all([
      listResources('role', { 'page[size]': 100 }),
      listResources('tag', { 'page[size]': 100 })
    ]);
    roleRows.value = roles.rows;
    tagRows.value = tags.rows;
  } catch { /* optional */ }
});

function applyTheme(id?: string) {
  if (id) theme.value = id;
  localStorage.setItem('app-theme', theme.value);
  document.documentElement.setAttribute('data-theme', theme.value);
  message.value = '主题已更新。';
}
async function resetProfileForm() {
  error.value = ''; message.value = '';
  await loadProfile();
}
async function saveProfile() {
  if (savingProfile.value) return;
  error.value = ''; message.value = '';
  savingProfile.value = true;
  try {
    const payload: Record<string, any> = {};
    for (const key of PROFILE_FIELDS) {
      const raw = profile.value[key];
      const value = typeof raw === 'string' ? raw.trim() : raw;
      payload[key] = value === '' || value === undefined || value === null ? null : value;
    }
    if (profileId.value) {
      await updateResource('user-profile', profileId.value, payload);
    } else {
      const created = await createResource('user-profile', { ...payload, user_id: me.value?.id });
      profileId.value = created.id;
    }
    // 重新拉取确保表单与数据库一致
    const res = await listResources('user-profile', { 'filter[id]': profileId.value || '', 'page[size]': 1 });
    const saved = res.rows[0];
    if (saved) {
      const next = emptyProfile();
      for (const key of PROFILE_FIELDS) {
        const value = saved[key];
        if (value === null || value === undefined) continue;
        next[key] = key === 'date_of_birth' ? String(value).slice(0, 10) : String(value);
      }
      profile.value = next;
    }
    message.value = '个人资料已保存。';
  } catch (e: any) { error.value = e.message; }
  finally { savingProfile.value = false; }
}
/** 读取当前组织的设置与基础信息，回填表单与概览卡片 */
async function loadOrg() {
  orgForm.value = {
    name: auth.currentOrg?.name || '',
    currency: '人民币', timezone: 'UTC', unit_system: '公制', date_format: 'YYYY-MM-DD'
  };
  orgMeta.value = { public_id: auth.currentOrg?.public_id || '', account_type: '', status: '' };
  if (!auth.currentOrg?.id) return;
  try {
    const orgDoc = await apiFetch<any>(`/api/v1/organizations/${auth.currentOrg.id}`);
    const attr = orgDoc.data?.attributes || {};
    orgForm.value = {
      name: attr.name || orgForm.value.name,
      currency: attr.currency || orgForm.value.currency,
      timezone: attr.timezone || orgForm.value.timezone,
      unit_system: attr.unit_system || orgForm.value.unit_system,
      date_format: attr.date_format || orgForm.value.date_format
    };
    orgMeta.value = {
      public_id: attr.public_id || orgMeta.value.public_id,
      account_type: attr.account_type || '',
      status: attr.status || ''
    };
  } catch { /* keep defaults */ }
}
async function resetOrgForm() {
  error.value = ''; message.value = '';
  await loadOrg();
}
async function saveOrg() {
  if (savingOrg.value) return;
  error.value = ''; message.value = '';
  savingOrg.value = true;
  try {
    if (auth.currentOrg) {
      await updateResource('organization', auth.currentOrg.id, orgForm.value);
      // 刷新会话，让侧栏/顶栏显示最新的组织名称
      await auth.loadSession();
      await loadOrg();
    }
    message.value = '组织设置已保存。';
  } catch (e: any) { error.value = e.message; }
  finally { savingOrg.value = false; }
}

/* 角色 / 标签：原独立菜单现已合并至设置页标签中管理 */
async function loadEmbedded(type: 'role' | 'tag') {
  try {
    const { rows } = await listResources(type, { 'page[size]': 100 });
    if (type === 'role') roleRows.value = rows;
    else tagRows.value = rows;
  } catch (e: any) { error.value = e.message; }
}
function openEmbedded(type: 'role' | 'tag', row?: Record<string, any>) {
  embeddedType.value = type;
  error.value = ''; message.value = '';
  embeddedEditingId.value = row?.id || null;
  embeddedForm.value = row ? { ...row } : {};
  embeddedOpen.value = true;
}
async function saveEmbedded() {
  if (embeddedBusy.value) return;
  error.value = ''; message.value = '';
  embeddedBusy.value = true;
  try {
    const cfg = embeddedCfg.value;
    const payload: Record<string, any> = {};
    cfg.fields.forEach(field => {
      const value = embeddedForm.value[field.key];
      if (field.type === 'checkbox') payload[field.key] = !!value;
      else if (value !== undefined && value !== '') payload[field.key] = value;
    });
    if (embeddedEditingId.value) await updateResource(cfg.type, embeddedEditingId.value, payload);
    else await createResource(cfg.type, payload);
    embeddedOpen.value = false;
    await loadEmbedded(embeddedType.value);
    message.value = `${cfg.title}已保存。`;
  } catch (e: any) { error.value = e.message; }
  finally { embeddedBusy.value = false; }
}
async function removeEmbedded() {
  if (!embeddedEditingId.value || embeddedBusy.value) return;
  const cfg = embeddedCfg.value;
  if (!confirm(`确定删除${cfg.title}「${embeddedForm.value.name || embeddedEditingId.value}」吗？`)) return;
  embeddedBusy.value = true;
  error.value = ''; message.value = '';
  try {
    await deleteResource(cfg.type, embeddedEditingId.value);
    embeddedOpen.value = false;
    await loadEmbedded(embeddedType.value);
    message.value = `${cfg.title}已删除。`;
  } catch (e: any) { error.value = e.message; }
  finally { embeddedBusy.value = false; }
}

/** 系统角色（管理员等）不允许删除 */
function canDeleteRole(row: Record<string, any>) {
  return !row.is_system;
}
/** 角色列表操作栏删除：若角色已分配给成员，确认后一并移除分配关系 */
async function deleteRoleRow(row: Record<string, any>) {
  if (row.is_system) return;
  error.value = ''; message.value = '';
  try {
    const { rows: assignments } = await listResources('user-role', { 'filter[role_id]': row.id, 'page[size]': 100 });
    const tip = assignments.length
      ? `角色「${row.name || row.id}」已分配给 ${assignments.length} 个成员，删除后将同时移除这些分配。确定删除吗？`
      : `确定删除角色「${row.name || row.id}」吗？`;
    if (!confirm(tip)) return;
    for (const a of assignments) await deleteResource('user-role', a.id);
    await deleteResource('role', row.id);
    await loadEmbedded('role');
    message.value = '角色已删除。';
  } catch (e: any) { error.value = e.message; }
}

/* 成员查看：按成员关系 ID 拉取账号、本组织个人资料与角色 */
async function openMember(row: Record<string, any>) {
  memberOpen.value = true;
  memberDetail.value = null;
  memberError.value = '';
  if (!row?.id) {
    memberError.value = '成员数据缺少标识（id），请刷新页面后重试。';
    return;
  }
  memberLoading.value = true;
  try {
    const doc = await apiFetch<any>(`/api/v1/members/${encodeURIComponent(row.id)}`);
    const attrs = doc?.data?.attributes || {};
    memberDetail.value = { id: doc?.data?.id || row.id, ...attrs };
  } catch (e: any) { memberError.value = e.message; }
  finally { memberLoading.value = false; }
}
const memberProfile = computed<any>(() => memberDetail.value?.profile || null);
const memberName = computed(() => {
  const p = memberProfile.value;
  return (p ? joinName(p.first_name, p.last_name) : '') || memberDetail.value?.username || memberDetail.value?.email || '成员';
});
const memberStatusText = computed(() => {
  const s = memberDetail.value?.status;
  if (!s || s === 'active' || s === '正常') return '正常';
  if (s === 'suspended' || s === '已停用') return '已停用';
  return s;
});
const memberStatusClass = computed(() => (memberStatusText.value === '正常' ? 'badge badge-success' : 'badge badge-danger'));
const memberSourceText = computed(() => (memberDetail.value?.is_super_admin ? '平台管理员' : '组织成员'));
const memberAddress = computed(() => {
  const p = memberProfile.value;
  if (!p) return '—';
  return [p.address, p.city, p.state, p.postal_code].map((s: string) => (s || '').trim()).filter(Boolean).join(' · ') || '—';
});
function formatTime(value: any, dateOnly = false): string {
  if (!value) return '—';
  const s = String(value);
  if (!/^\d{4}-\d{2}-\d{2}/.test(s)) return s;
  return dateOnly ? s.slice(0, 10) : s.slice(0, 16).replace('T', ' ');
}

watch(tab, next => {
  if (next === 'roles') loadEmbedded('role');
  else if (next === 'tags') loadEmbedded('tag');
});
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>设置</h1><p>账号、组织与外观设置</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="message" class="alert alert-success">{{ message }}</div>
    <div class="tabs">
      <button class="tab" :class="{ active: tab === 'profile' }" @click="tab = 'profile'">个人资料</button>
      <button class="tab" :class="{ active: tab === 'organization' }" @click="tab = 'organization'">组织</button>
      <button class="tab" :class="{ active: tab === 'users' }" @click="tab = 'users'">成员</button>
      <button class="tab" :class="{ active: tab === 'roles' }" @click="tab = 'roles'">角色</button>
      <button class="tab" :class="{ active: tab === 'tags' }" @click="tab = 'tags'">标签</button>
      <button class="tab" :class="{ active: tab === 'appearance' }" @click="tab = 'appearance'">外观</button>
      <button class="tab" :class="{ active: tab === 'billing' }" @click="tab = 'billing'">账单</button>
    </div>

    <div v-if="tab === 'profile'" class="profile-layout">
      <div class="card profile-card">
        <div class="profile-avatar">{{ avatarText }}</div>
        <h3 class="profile-name">{{ displayName }}</h3>
        <p class="profile-email">{{ auth.email || '—' }}</p>
        <div class="profile-meta">
          <div class="profile-meta-row"><span>账号名称</span><strong>{{ auth.username || '—' }}</strong></div>
          <div class="profile-meta-row"><span>所属组织</span><strong>{{ auth.currentOrg?.name || '—' }}</strong></div>
          <div class="profile-meta-row"><span>账号类型</span><strong>{{ auth.superAdmin ? '平台管理员' : '组织成员' }}</strong></div>
          <div class="profile-meta-row"><span>联系电话</span><strong>{{ profile.phone_number || '未填写' }}</strong></div>
          <div class="profile-meta-row"><span>所在地</span><strong>{{ locationText }}</strong></div>
        </div>
      </div>

      <div class="card profile-form-card">
        <div class="card-header">
          <h3>我的资料</h3>
          <span class="list-sub">{{ profileLoading ? '加载中...' : '用于维修工单、检查记录等页面的署名' }}</span>
        </div>

        <div class="profile-section">
          <div class="profile-section-title">基本资料</div>
          <div class="form-grid">
            <div class="field"><label>姓</label><input v-model="profile.first_name" placeholder="如：周" /></div>
            <div class="field"><label>名</label><input v-model="profile.last_name" placeholder="如：明远" /></div>
            <div class="field"><label>常用称呼</label><input v-model="profile.other_name" placeholder="选填，如英文名或昵称" /></div>
            <div class="field"><label>出生日期</label><input v-model="profile.date_of_birth" type="date" /></div>
          </div>
        </div>

        <div class="profile-section">
          <div class="profile-section-title">联系方式</div>
          <div class="form-grid">
            <div class="field"><label>手机号</label><input v-model="profile.phone_number" placeholder="如：+86 138 0000 0000" /></div>
            <div class="field"><label>备用电话</label><input v-model="profile.secondary_phone_number" placeholder="选填" /></div>
          </div>
        </div>

        <div class="profile-section">
          <div class="profile-section-title">居住地址</div>
          <div class="form-grid">
            <div class="field full"><label>详细地址</label><input v-model="profile.address" placeholder="街道、门牌号、楼栋等" /></div>
            <div class="field"><label>城市</label><input v-model="profile.city" placeholder="如：卡布韦" /></div>
            <div class="field"><label>省份 / 州</label><input v-model="profile.state" placeholder="如：中央省" /></div>
            <div class="field"><label>邮政编码</label><input v-model="profile.postal_code" placeholder="选填" /></div>
          </div>
        </div>

        <div class="profile-actions">
          <button class="btn btn-primary" :disabled="savingProfile || profileLoading" @click="saveProfile">
            {{ savingProfile ? '保存中...' : '保存资料' }}
          </button>
          <button class="btn btn-ghost" :disabled="savingProfile || profileLoading" @click="resetProfileForm">重置</button>
        </div>
      </div>
    </div>

    <div v-else-if="tab === 'organization'" class="profile-layout">
      <div class="card profile-card">
        <div class="profile-avatar">{{ orgAvatar }}</div>
        <h3 class="profile-name">{{ orgForm.name || auth.currentOrg?.name || '组织' }}</h3>
        <p class="profile-email">{{ orgMeta.public_id || '—' }}</p>
        <div class="profile-meta">
          <div class="profile-meta-row">
            <span>组织标识</span>
            <strong style="font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace">{{ orgMeta.public_id || '—' }}</strong>
          </div>
          <div class="profile-meta-row"><span>组织类型</span><strong>{{ orgMeta.account_type || '—' }}</strong></div>
          <div class="profile-meta-row"><span>账户状态</span><strong>{{ orgStatusText }}</strong></div>
          <div class="profile-meta-row"><span>成员数量</span><strong>{{ members.length }} 人</strong></div>
          <div class="profile-meta-row"><span>角色数量</span><strong>{{ roleRows.length }} 个</strong></div>
          <div class="profile-meta-row"><span>我的身份</span><strong>{{ auth.currentOrg?.owner ? '组织所有者' : '组织成员' }}</strong></div>
          <div class="profile-meta-row"><span>可用权限</span><strong>{{ auth.currentOrg?.permissions?.length || 0 }} 项</strong></div>
        </div>
      </div>

      <div class="card profile-form-card">
        <div class="card-header">
          <h3>组织设置</h3>
          <span class="list-sub">仅影响本组织内的展示与统计口径</span>
        </div>

        <div class="profile-section">
          <div class="profile-section-title">基本信息</div>
          <div class="form-grid">
            <div class="field">
              <label>组织名称</label>
              <input v-model="orgForm.name" placeholder="如：卡布韦运输有限公司" />
            </div>
            <div class="field">
              <label>组织标识</label>
              <input :value="orgMeta.public_id" disabled />
              <span class="list-sub">用于访问地址，创建后不可修改</span>
            </div>
          </div>
        </div>

        <div class="profile-section">
          <div class="profile-section-title">区域与格式</div>
          <div class="form-grid">
            <div class="field">
              <label>币种</label>
              <select v-model="orgForm.currency">
                <option v-for="opt in CURRENCY_OPTIONS" :key="opt" :value="opt">{{ opt }}</option>
                <option v-if="orgForm.currency && !CURRENCY_OPTIONS.includes(orgForm.currency)" :value="orgForm.currency">{{ orgForm.currency }}</option>
              </select>
            </div>
            <div class="field">
              <label>时区</label>
              <select v-model="orgForm.timezone">
                <option v-for="opt in TIMEZONE_OPTIONS" :key="opt" :value="opt">{{ opt }}</option>
                <option v-if="orgForm.timezone && !TIMEZONE_OPTIONS.includes(orgForm.timezone)" :value="orgForm.timezone">{{ orgForm.timezone }}</option>
              </select>
            </div>
            <div class="field">
              <label>单位制</label>
              <select v-model="orgForm.unit_system">
                <option v-for="opt in UNIT_OPTIONS" :key="opt" :value="opt">{{ opt }}</option>
                <option v-if="orgForm.unit_system && !UNIT_OPTIONS.includes(orgForm.unit_system)" :value="orgForm.unit_system">{{ orgForm.unit_system }}</option>
              </select>
            </div>
            <div class="field">
              <label>日期格式</label>
              <select v-model="orgForm.date_format">
                <option v-for="opt in DATE_FORMAT_OPTIONS" :key="opt" :value="opt">{{ opt }}</option>
                <option v-if="orgForm.date_format && !DATE_FORMAT_OPTIONS.includes(orgForm.date_format)" :value="orgForm.date_format">{{ orgForm.date_format }}</option>
              </select>
            </div>
          </div>
        </div>

        <div class="profile-actions">
          <button class="btn btn-primary" :disabled="savingOrg" @click="saveOrg">{{ savingOrg ? '保存中...' : '保存设置' }}</button>
          <button class="btn btn-ghost" :disabled="savingOrg" @click="resetOrgForm">重置</button>
        </div>
      </div>
    </div>

    <div v-else-if="tab === 'users'" class="card">
      <div class="card-header"><h3>组织成员</h3></div>
      <DataTable :rows="members" :columns="['email', 'username', 'status']" @open="openMember" />
    </div>

    <div v-else-if="tab === 'roles'" class="card">
      <div class="card-header">
        <h3>角色</h3>
        <button class="btn btn-primary btn-sm" @click="openEmbedded('role')">+ 新增角色</button>
      </div>
      <DataTable
        :rows="roleRows" :columns="['name', 'description', 'is_system']"
        :show-delete="true" :can-delete="canDeleteRole"
        @open="openEmbedded('role', $event)" @delete="deleteRoleRow"
      />
    </div>

    <div v-else-if="tab === 'tags'" class="card">
      <div class="card-header">
        <h3>标签</h3>
        <button class="btn btn-primary btn-sm" @click="openEmbedded('tag')">+ 新增标签</button>
      </div>
      <DataTable :rows="tagRows" :columns="['name', 'color']" @open="openEmbedded('tag', $event)" />
    </div>

    <div v-else-if="tab === 'appearance'" class="appearance-layout">
      <div class="card">
        <div class="card-header">
          <h3>配色主题</h3>
          <span class="list-sub">点击卡片即可切换，立即生效</span>
        </div>
        <div class="theme-grid">
          <button
            v-for="t in THEMES" :key="t.id" type="button" class="theme-card"
            :class="{ active: theme === t.id }" :aria-pressed="theme === t.id" @click="applyTheme(t.id)"
          >
            <span class="theme-preview" :style="{ background: t.bg }">
              <span class="theme-preview-side" :style="{ background: t.sidebar }"></span>
              <span class="theme-preview-main">
                <span class="theme-preview-bar" :style="{ background: t.brand }"></span>
                <span class="theme-preview-row">
                  <span class="theme-preview-block"></span>
                  <span class="theme-preview-block"></span>
                </span>
                <span class="theme-preview-line"></span>
                <span class="theme-preview-line short"></span>
                <span class="theme-preview-btn" :style="{ background: t.brand }"></span>
              </span>
            </span>
            <span class="theme-card-body">
              <span class="theme-card-title">
                <span>{{ t.name }}</span>
                <span v-if="theme === t.id" class="badge badge-brand">当前主题</span>
              </span>
              <span class="theme-card-desc">{{ t.desc }}</span>
              <span class="theme-swatches">
                <span class="theme-swatch" :style="{ background: t.sidebar }" title="侧栏色"></span>
                <span class="theme-swatch" :style="{ background: t.brand }" title="强调色"></span>
                <span class="theme-swatch" :style="{ background: t.brandSoft }" title="浅色强调"></span>
              </span>
            </span>
          </button>
        </div>
      </div>

      <div class="card appearance-tips">
        <div class="card-header"><h3>关于主题</h3></div>
        <p>主题只保存在当前浏览器（localStorage 的 app-theme），不会影响同组织的其他成员；刷新或重新打开页面后仍保持所选主题。切换后侧栏、按钮、徽标等强调色立即更新。</p>
      </div>
    </div>

    <div v-else class="card"><h3>账单</h3><p style="color:var(--text-muted)">账单为可选模块，默认未启用。</p></div>

    <div v-if="embeddedOpen" class="modal-backdrop" @click.self="embeddedOpen = false">
      <div class="modal">
        <div class="modal-header">
          <h3>{{ embeddedEditingId ? '编辑' : '新增' }}{{ embeddedCfg.title }}</h3>
          <button class="icon-btn" @click="embeddedOpen = false">✕</button>
        </div>
        <div class="modal-body"><ResourceForm :fields="embeddedCfg.fields" v-model="embeddedForm" /></div>
        <div class="modal-footer">
          <button
            v-if="embeddedEditingId && !(embeddedType === 'role' && embeddedForm.is_system)"
            class="btn btn-danger" style="margin-right:auto" :disabled="embeddedBusy" @click="removeEmbedded"
          >删除</button>
          <button class="btn btn-ghost" @click="embeddedOpen = false">取消</button>
          <button class="btn btn-primary" :disabled="embeddedBusy" @click="saveEmbedded">{{ embeddedBusy ? '保存中...' : '保存' }}</button>
        </div>
      </div>
    </div>
    <div v-if="memberOpen" class="modal-backdrop" @click.self="memberOpen = false">
      <div class="modal member-modal">
        <div class="modal-header">
          <h3>成员详情</h3>
          <button class="icon-btn" @click="memberOpen = false">✕</button>
        </div>
        <div class="modal-body">
          <p v-if="memberLoading" class="list-sub">加载中...</p>
          <div v-else-if="memberError" class="alert alert-error" style="margin-bottom:0">{{ memberError }}</div>
          <template v-else-if="memberDetail">
            <div class="member-head">
              <div class="profile-avatar member-avatar">{{ memberName.slice(0, 1).toUpperCase() }}</div>
              <div class="member-head-main">
                <div class="member-head-name">{{ memberName }}</div>
                <div class="list-sub">{{ memberDetail.email || '—' }}<template v-if="memberDetail.username"> · {{ memberDetail.username }}</template></div>
              </div>
              <span :class="memberStatusClass">{{ memberStatusText }}</span>
            </div>

            <div class="profile-section">
              <div class="profile-section-title">账号信息</div>
              <div class="profile-meta member-meta">
                <div class="profile-meta-row"><span>邮箱</span><strong>{{ memberDetail.email || '—' }}</strong></div>
                <div class="profile-meta-row"><span>用户名</span><strong>{{ memberDetail.username || '—' }}</strong></div>
                <div class="profile-meta-row"><span>成员状态</span><strong>{{ memberStatusText }}</strong></div>
                <div class="profile-meta-row"><span>账号类型</span><strong>{{ memberSourceText }}</strong></div>
                <div class="profile-meta-row"><span>加入组织时间</span><strong>{{ formatTime(memberDetail.inserted_at) }}</strong></div>
                <div class="profile-meta-row"><span>最近更新</span><strong>{{ formatTime(memberDetail.updated_at) }}</strong></div>
              </div>
            </div>

            <div class="profile-section">
              <div class="profile-section-title">个人资料</div>
              <div v-if="memberProfile" class="profile-meta member-meta">
                <div class="profile-meta-row"><span>姓名</span><strong>{{ joinName(memberProfile.first_name, memberProfile.last_name) || '—' }}</strong></div>
                <div class="profile-meta-row"><span>常用称呼</span><strong>{{ memberProfile.other_name || '—' }}</strong></div>
                <div class="profile-meta-row"><span>出生日期</span><strong>{{ formatTime(memberProfile.date_of_birth, true) }}</strong></div>
                <div class="profile-meta-row"><span>手机号</span><strong>{{ memberProfile.phone_number || '—' }}</strong></div>
                <div class="profile-meta-row"><span>备用电话</span><strong>{{ memberProfile.secondary_phone_number || '—' }}</strong></div>
                <div class="profile-meta-row"><span>居住地址</span><strong>{{ memberAddress }}</strong></div>
              </div>
              <p v-else class="list-sub" style="margin:0">该成员尚未填写个人资料。</p>
            </div>

            <div class="profile-section" style="border-bottom:0;margin-bottom:0;padding-bottom:0">
              <div class="profile-section-title">已分配角色</div>
              <div v-if="memberDetail.roles?.length" class="member-roles">
                <span v-for="r in memberDetail.roles" :key="r.id" class="badge badge-brand" :title="r.description || ''">
                  {{ r.name || r.id }}<template v-if="r.is_system"> · 系统</template>
                </span>
              </div>
              <p v-else class="list-sub" style="margin:0">暂未分配角色。</p>
            </div>
          </template>
        </div>
        <div class="modal-footer">
          <button class="btn btn-ghost" @click="memberOpen = false">关闭</button>
        </div>
      </div>
    </div>
  </AppShell>
</template>

<style scoped>
.member-modal { max-width: 560px; }
.member-head { display: flex; align-items: center; gap: 12px; padding-bottom: 14px; margin-bottom: 14px; border-bottom: 1px dashed var(--border); }
.member-avatar { width: 48px; height: 48px; font-size: 18px; margin: 0; flex: 0 0 auto; }
.member-head-main { flex: 1; min-width: 0; }
.member-head-name { font-size: 15px; font-weight: 700; }
.member-meta { margin-top: 0; padding-top: 0; border-top: 0; }
.member-roles { display: flex; flex-wrap: wrap; gap: 8px; }
</style>
