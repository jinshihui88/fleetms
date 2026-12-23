<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';
import AppShell from '../components/AppShell.vue';

const props = defineProps<{ create?: boolean }>();
const auth = useAuthStore();
const router = useRouter();
const name = ref('');
const error = ref('');
onMounted(() => auth.loadSession());

function open(publicId: string) {
  auth.selectOrg(publicId);
  router.push(`/o/${publicId}`);
}
async function createOrg() {
  try {
    const org = await auth.createOrganization(name.value);
    if (org?.public_id) open(org.public_id);
  } catch (e: any) {
    error.value = e.message || 'Unable to create organization.';
  }
}
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>{{ props.create ? 'New organization' : 'Choose a workspace' }}</h1><p>Each organization has its own isolated fleet data.</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="props.create" class="card" style="max-width:460px">
      <div class="field"><label>Organization name</label><input v-model="name" placeholder="e.g. Kabwe Haulage Ltd" /></div>
      <button class="btn btn-primary" @click="createOrg">Create organization</button>
    </div>
    <div v-else class="grid grid-3">
      <div v-for="org in auth.organizations" :key="org.public_id" class="card">
        <h3>{{ org.name }}</h3>
        <p style="color:var(--text-muted);font-size:12px">{{ org.public_id }} · {{ org.permissions.length }} permissions</p>
        <button class="btn btn-primary btn-sm" @click="open(org.public_id)">Open workspace</button>
      </div>
      <router-link to="/orgs/new" class="card" style="display:grid;place-items:center;border-style:dashed">+ Create organization</router-link>
    </div>
  </AppShell>
</template>
