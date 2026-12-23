<script setup lang="ts">
import { ref } from 'vue';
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
const name = ref('');
const error = ref('');
const message = ref('');
const busy = ref(false);

async function onSubmit() {
  error.value = '';
  busy.value = true;
  try {
    if (props.mode === 'forgot') {
      await apiFetch('/api/v1/request-password-reset', {
        method: 'POST', body: JSON.stringify({ email: email.value })
      });
      message.value = 'Password reset instructions sent.';
    } else if (props.mode === 'reset') {
      await apiFetch('/api/v1/reset-password', {
        method: 'POST', body: JSON.stringify({ token: route.params.token, password: newPassword.value })
      });
      message.value = 'Password reset successful. Please log in.';
    } else {
      await auth.login({ email: email.value, password: password.value });
      router.push(auth.currentOrg ? `/o/${auth.currentOrg.public_id}` : '/orgs');
    }
  } catch (e: any) {
    error.value = e.message || 'Unable to sign in.';
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="auth-page">
    <div class="card auth-card">
      <img src="/logo_light.svg" alt="FleetMS" style="height:34px;margin-bottom:16px" />
      <h1>{{ mode === 'forgot' ? 'Forgot password' : mode === 'reset' ? 'Reset password' : 'Sign in' }}</h1>
      <p class="subtitle">Fleet maintenance &amp; management</p>
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <div v-if="message" class="alert alert-success">{{ message }}</div>

      <form @submit.prevent="onSubmit">
        <div v-if="mode !== 'reset'" class="field">
          <label>Email</label>
          <input v-model="email" type="email" required autocomplete="email" placeholder="manager@kabwehaulage.example" />
        </div>
        <div v-if="mode === 'reset'" class="field">
          <label>New password</label>
          <input v-model="newPassword" type="password" required minlength="8" />
        </div>
        <div v-else-if="mode !== 'forgot'" class="field">
          <label>Password</label>
          <input v-model="password" type="password" required autocomplete="current-password" />
        </div>
        <button class="btn btn-primary" style="width:100%" :disabled="busy">
          {{ busy ? 'Please wait...' : mode === 'forgot' ? 'Send reset link' : mode === 'reset' ? 'Set password' : 'Sign in' }}
        </button>
      </form>
      <div class="auth-footer">
        <router-link to="/forgot-password">Forgot password?</router-link>
        <router-link to="/register">Create an account</router-link>
      </div>
    </div>
  </div>
</template>
