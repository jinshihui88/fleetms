<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';
import { apiFetch } from '../api/client';

const props = defineProps<{ mode?: string }>();
const router = useRouter();
const route = useRoute();
const auth = useAuthStore();
const email = ref('');
const password = ref('');
const newPassword = ref('');
const error = ref('');
const message = ref('');
const busy = ref(false);
const showPassword = ref(false);

const heading = computed(() =>
  props.mode === 'forgot' ? '忘记密码' : props.mode === 'reset' ? '重置密码' : '登录'
);
const subtitle = computed(() =>
  props.mode === 'forgot'
    ? '输入注册邮箱，我们将发送密码重置链接'
    : props.mode === 'reset'
      ? '请为您的账号设置一个新的登录密码'
      : '车辆档案与资质管理系统'
);
const submitLabel = computed(() =>
  props.mode === 'forgot' ? '发送重置链接' : props.mode === 'reset' ? '设置密码' : '登录'
);

async function onSubmit() {
  error.value = '';
  busy.value = true;
  try {
    if (props.mode === 'forgot') {
      await apiFetch('/api/v1/request-password-reset', {
        method: 'POST', body: JSON.stringify({ email: email.value })
      });
      message.value = '密码重置邮件已发送。';
    } else if (props.mode === 'reset') {
      await apiFetch('/api/v1/reset-password', {
        method: 'POST', body: JSON.stringify({ token: route.params.token, password: newPassword.value })
      });
      message.value = '密码重置成功，请登录。';
    } else {
      await auth.login({ email: email.value, password: password.value });
      router.push(auth.currentOrg ? `/o/${auth.currentOrg.public_id}` : '/orgs');
    }
  } catch (e: any) {
    error.value = e.message || '登录失败。';
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="auth-page">
    <div class="auth-shell">
      <header class="auth-brand">
        <h1>{{ heading }}</h1>
        <p>{{ subtitle }}</p>
      </header>

      <div class="card auth-card">
        <div v-if="error" class="alert alert-error" role="alert">{{ error }}</div>
        <div v-if="message" class="alert alert-success">{{ message }}</div>

        <form class="auth-form" @submit.prevent="onSubmit">
          <div v-if="mode !== 'reset'" class="field">
            <label for="auth-email">邮箱</label>
            <div class="auth-input">
              <svg class="input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <rect x="3" y="5" width="18" height="14" rx="2.5" />
                <path d="m3.5 7 8.5 6 8.5-6" />
              </svg>
              <input id="auth-email" v-model="email" type="email" required autocomplete="email" placeholder="请输入邮箱" />
            </div>
          </div>

          <div v-if="mode === 'reset'" class="field">
            <label for="auth-new-password">新密码</label>
            <div class="auth-input has-toggle">
              <svg class="input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <rect x="4.5" y="10.5" width="15" height="9.5" rx="2.5" />
                <path d="M8 10.5V8a4 4 0 0 1 8 0v2.5" />
              </svg>
              <input id="auth-new-password" v-model="newPassword" :type="showPassword ? 'text' : 'password'" required minlength="8" autocomplete="new-password" placeholder="至少 8 位字符" />
              <button type="button" class="auth-toggle" @click="showPassword = !showPassword">{{ showPassword ? '隐藏' : '显示' }}</button>
            </div>
          </div>
          <div v-else-if="mode !== 'forgot'" class="field">
            <label for="auth-password">密码</label>
            <div class="auth-input has-toggle">
              <svg class="input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <rect x="4.5" y="10.5" width="15" height="9.5" rx="2.5" />
                <path d="M8 10.5V8a4 4 0 0 1 8 0v2.5" />
              </svg>
              <input id="auth-password" v-model="password" :type="showPassword ? 'text' : 'password'" required autocomplete="current-password" placeholder="请输入密码" />
              <button type="button" class="auth-toggle" @click="showPassword = !showPassword">{{ showPassword ? '隐藏' : '显示' }}</button>
            </div>
          </div>

          <button class="btn btn-primary auth-submit" type="submit" :disabled="busy">
            {{ busy ? '请稍候...' : submitLabel }}
          </button>
        </form>

        <div class="auth-footer">
          <template v-if="mode">
            <router-link to="/sign-in">返回登录</router-link>
          </template>
          <template v-else>
            <router-link to="/forgot-password">忘记密码？</router-link>
            <span class="auth-dot" aria-hidden="true"></span>
            <router-link to="/register">创建账号</router-link>
          </template>
        </div>
      </div>
    </div>
  </div>
</template>
