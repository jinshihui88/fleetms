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
    error.value = e.message || '创建组织失败。';
  }
}
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>{{ props.create ? '新建组织' : '选择工作区' }}</h1><p>每个组织的车队数据相互隔离。</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="props.create" class="card" style="max-width:460px">
      <div class="field"><label>组织名称</label><input v-model="name" placeholder="例如：卡布韦运输有限公司" /></div>
      <button class="btn btn-primary" @click="createOrg">创建组织</button>
    </div>
    <div v-else class="grid grid-3">
      <div v-for="org in auth.organizations" :key="org.public_id" class="card">
        <h3>{{ org.name }}</h3>
        <p style="color:var(--text-muted);font-size:12px">{{ org.public_id }} · {{ org.permissions.length }} 项权限</p>
        <button class="btn btn-primary btn-sm" @click="open(org.public_id)">进入工作区</button>
      </div>
      <router-link to="/orgs/new" class="card" style="display:grid;place-items:center;border-style:dashed">+ 创建组织</router-link>
    </div>
  </AppShell>
</template>
