<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';

const auth = useAuthStore();
const router = useRouter();
const name = ref('');
const email = ref('');
const password = ref('');
const error = ref('');
const busy = ref(false);

async function onSubmit() {
  error.value = '';
  busy.value = true;
  try {
    await auth.register({ name: name.value, email: email.value, password: password.value });
    await auth.login({ email: email.value, password: password.value });
    router.push('/orgs/new');
  } catch (e: any) {
    error.value = e.message || '注册失败。';
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="auth-page">
    <div class="card auth-card">
      <h1>创建账号</h1>
      <p class="subtitle">开始管理您的车队</p>
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <form @submit.prevent="onSubmit">
        <div class="field"><label>姓名</label><input v-model="name" required /></div>
        <div class="field"><label>邮箱</label><input v-model="email" type="email" required /></div>
        <div class="field"><label>密码</label><input v-model="password" type="password" required minlength="8" /></div>
        <button class="btn btn-primary" style="width:100%" :disabled="busy">注册</button>
      </form>
      <div class="auth-footer"><router-link to="/sign-in">返回登录</router-link></div>
    </div>
  </div>
</template>
