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
    const me = await apiFetch<any>('/api/v1/me');
    orgForm.value = {
      name: auth.currentOrg?.name || '',
      currency: 'USD', timezone: 'UTC', unit_system: 'metric', date_format: 'YYYY-MM-DD'
    };
  } catch (e: any) { error.value = e.message; }
  try {
    const doc = await apiFetch<any>('/api/v1/members');
    members.value = (doc.data || []).map((m: any) => m.attributes);
  } catch { /* optional */ }
});

function applyTheme() {
  localStorage.setItem('app-theme', theme.value);
  document.documentElement.setAttribute('data-theme', theme.value);
  message.value = 'Theme updated.';
}
async function saveProfile() {
  error.value = ''; message.value = '';
  try {
    await apiFetch('/api/v1/user-profiles', {
      method: 'POST', body: JSON.stringify({ data: { type: 'user-profile', attributes: profile.value } })
    });
    message.value = 'Profile saved.';
  } catch (e: any) { error.value = e.message; }
}
async function saveOrg() {
  error.value = ''; message.value = '';
  try {
    if (auth.currentOrg) {
      await updateResource('organization', auth.currentOrg.id, orgForm.value);
    }
    message.value = 'Organization settings saved.';
  } catch (e: any) { error.value = e.message; }
}
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>Settings</h1><p>Account, organization and appearance</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="message" class="alert alert-success">{{ message }}</div>
    <div class="tabs">
      <button class="tab" :class="{ active: tab === 'profile' }" @click="tab = 'profile'">Profile</button>
      <button class="tab" :class="{ active: tab === 'organization' }" @click="tab = 'organization'">Organization</button>
      <button class="tab" :class="{ active: tab === 'users' }" @click="tab = 'users'">Users</button>
      <button class="tab" :class="{ active: tab === 'appearance' }" @click="tab = 'appearance'">Appearance</button>
      <button class="tab" :class="{ active: tab === 'billing' }" @click="tab = 'billing'">Billing</button>
    </div>

    <div v-if="tab === 'profile'" class="card" style="max-width:560px">
      <h3 style="margin-bottom:12px">Your profile</h3>
      <p class="list-sub" style="margin-bottom:12px">{{ auth.email }}</p>
      <div class="field"><label>First name</label><input v-model="profile.first_name" /></div>
      <div class="field"><label>Last name</label><input v-model="profile.last_name" /></div>
      <div class="field"><label>Phone</label><input v-model="profile.phone_number" /></div>
      <div class="field"><label>Address</label><textarea v-model="profile.address" rows="2" /></div>
      <button class="btn btn-primary" @click="saveProfile">Save profile</button>
    </div>

    <div v-else-if="tab === 'organization'" class="card" style="max-width:560px">
      <h3 style="margin-bottom:12px">Organization settings</h3>
      <div class="field"><label>Name</label><input v-model="orgForm.name" /></div>
      <div class="field"><label>Currency</label><input v-model="orgForm.currency" /></div>
      <div class="field"><label>Timezone</label><input v-model="orgForm.timezone" /></div>
      <div class="field"><label>Unit system</label><input v-model="orgForm.unit_system" /></div>
      <div class="field"><label>Date format</label><input v-model="orgForm.date_format" /></div>
      <button class="btn btn-primary" @click="saveOrg">Save settings</button>
    </div>

    <div v-else-if="tab === 'users'" class="card">
      <div class="card-header"><h3>Organization members</h3></div>
      <DataTable :rows="members" :columns="['email', 'username', 'status']" :show-actions="false" />
    </div>

    <div v-else-if="tab === 'appearance'" class="card" style="max-width:400px">
      <h3 style="margin-bottom:12px">Color theme</h3>
      <div class="field">
        <label>Theme</label>
        <select v-model="theme" @change="applyTheme">
          <option value="midnight">Midnight navy</option>
          <option value="forest">Forest green</option>
          <option value="enterprise">Enterprise slate</option>
        </select>
      </div>
    </div>

    <div v-else class="card"><h3>Billing</h3><p style="color:var(--text-muted)">Billing is an optional module and is disabled by default.</p></div>
  </AppShell>
</template>
