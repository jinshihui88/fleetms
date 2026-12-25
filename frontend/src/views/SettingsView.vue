<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { apiFetch, updateResource } from '../api/client';
import { useAuthStore } from '../stores/auth';
import AppShell from '../components/AppShell.vue';
import DataTable from '../components/DataTable.vue';

const props = defineProps<{ tab?: string }>();
const auth = useAuthStore();
const tab = ref(props.tab || 'profile');
const profile = ref<any>({ first_name: '', last_name: '', phone_number: '', address: '' });
const orgForm = ref<any>({ name: '', currency: '', timezone: '', unit_system: '', date_format: '' });
const members = ref<any[]>([]);
const passwordForm = ref({ current: '', new: '' });
const message = ref('');
const error = ref('');
const theme = ref(localStorage.getItem('app-theme') || 'midnight');

onMounted(async () => {
  try {
    await apiFetch<any>('/api/v1/me');
    orgForm.value = {
      name: auth.currentOrg?.name || '',
      currency: '人民币', timezone: 'UTC', unit_system: '公制', date_format: 'YYYY-MM-DD'
    };
    if (auth.currentOrg?.id) {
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
      } catch { /* keep defaults */ }
    }
  } catch (e: any) { error.value = e.message; }
  try {
    const doc = await apiFetch<any>('/api/v1/members');
    members.value = (doc.data || []).map((m: any) => m.attributes);
  } catch { /* optional */ }
});

function applyTheme() {
  localStorage.setItem('app-theme', theme.value);
  document.documentElement.setAttribute('data-theme', theme.value);
  message.value = '主题已更新。';
}
async function saveProfile() {
  error.value = ''; message.value = '';
  try {
    await apiFetch('/api/v1/user-profiles', {
      method: 'POST', body: JSON.stringify({ data: { type: 'user-profile', attributes: profile.value } })
    });
    message.value = '个人资料已保存。';
  } catch (e: any) { error.value = e.message; }
}
async function saveOrg() {
  error.value = ''; message.value = '';
  try {
    if (auth.currentOrg) {
      await updateResource('organization', auth.currentOrg.id, orgForm.value);
    }
    message.value = '组织设置已保存。';
  } catch (e: any) { error.value = e.message; }
}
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
      <button class="tab" :class="{ active: tab === 'appearance' }" @click="tab = 'appearance'">外观</button>
      <button class="tab" :class="{ active: tab === 'billing' }" @click="tab = 'billing'">账单</button>
    </div>

    <div v-if="tab === 'profile'" class="card" style="max-width:560px">
      <h3 style="margin-bottom:12px">我的资料</h3>
      <p class="list-sub" style="margin-bottom:12px">{{ auth.email }}</p>
      <div class="field"><label>姓</label><input v-model="profile.first_name" /></div>
      <div class="field"><label>名</label><input v-model="profile.last_name" /></div>
      <div class="field"><label>电话</label><input v-model="profile.phone_number" /></div>
      <div class="field"><label>地址</label><textarea v-model="profile.address" rows="2" /></div>
      <button class="btn btn-primary" @click="saveProfile">保存资料</button>
    </div>

    <div v-else-if="tab === 'organization'" class="card" style="max-width:560px">
      <h3 style="margin-bottom:12px">组织设置</h3>
      <div class="field"><label>组织名称</label><input v-model="orgForm.name" /></div>
      <div class="field"><label>币种</label><input v-model="orgForm.currency" /></div>
      <div class="field"><label>时区</label><input v-model="orgForm.timezone" /></div>
      <div class="field"><label>单位制</label><input v-model="orgForm.unit_system" /></div>
      <div class="field"><label>日期格式</label><input v-model="orgForm.date_format" /></div>
      <button class="btn btn-primary" @click="saveOrg">保存设置</button>
    </div>

    <div v-else-if="tab === 'users'" class="card">
      <div class="card-header"><h3>组织成员</h3></div>
      <DataTable :rows="members" :columns="['email', 'username', 'status']" :show-actions="false" />
    </div>

    <div v-else-if="tab === 'appearance'" class="card" style="max-width:400px">
      <h3 style="margin-bottom:12px">配色主题</h3>
      <div class="field">
        <label>主题</label>
        <select v-model="theme" @change="applyTheme">
          <option value="midnight">午夜深蓝</option>
          <option value="forest">森林绿</option>
          <option value="enterprise">商务石板</option>
        </select>
      </div>
    </div>

    <div v-else class="card"><h3>账单</h3><p style="color:var(--text-muted)">账单为可选模块，默认未启用。</p></div>
  </AppShell>
</template>
