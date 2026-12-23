<script setup lang="ts">
import { ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { apiFetch } from '../api/client';
import AppShell from '../components/AppShell.vue';

const route = useRoute();
const router = useRouter();
const orgId = String(route.params.orgId || '');
const file = ref<File | null>(null);
const result = ref<any>(null);
const error = ref('');
const busy = ref(false);

async function upload() {
  if (!file.value) return;
  busy.value = true;
  error.value = '';
  const fd = new FormData();
  fd.append('file', file.value);
  try {
    result.value = await apiFetch('/api/v1/vehicles/import', { method: 'POST', body: fd });
  } catch (e: any) { error.value = e.message; }
  finally { busy.value = false; }
}
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>Bulk vehicle import</h1><p>Onboard an existing fleet from a CSV file</p></div></div>
    <div class="card" style="max-width:640px">
      <p><a :href="`/o/${orgId}/vehicles/import-template.csv`" download>Download CSV template</a></p>
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <div v-if="result" class="alert alert-success">Imported {{ result.created }} vehicles. {{ result.errors?.length || 0 }} errors.</div>
      <ul v-if="result?.errors?.length"><li v-for="(e, i) in result.errors" :key="i">{{ e }}</li></ul>
      <div class="field"><label>CSV file</label><input type="file" accept=".csv,text/csv" @change="file = ($event.target as HTMLInputElement).files?.[0] || null" /></div>
      <button class="btn btn-primary" :disabled="busy || !file" @click="upload">{{ busy ? 'Importing...' : 'Import vehicles' }}</button>
      <button class="btn btn-ghost" @click="router.push(`/o/${orgId}/vehicles`)">Back to vehicles</button>
    </div>
  </AppShell>
</template>
